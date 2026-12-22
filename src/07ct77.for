      subroutine cttax77(d,c,statax,law)                                  
c check 3%add-back for filing status through many years and sep
      implicit double precision (A-H,O-Z)       
c phaseout needs explaining possible fix.
      parameter (last=2024,las=1)                                
      logical in
      logical isexe,agevars,depvars,ispuf,ctfile
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      dimension fd(255)
      dimension tab(2,10),tab84(2,6),tab85(2,13),tab86(2,12),                   
     & tab89(2,14), tab91(2,14),reic(2011:2025),                                
     & tab96s(2,2),tab96h(2,2),tab96m(2,2),                                     
     & tab97s(2,2),tab97h(2,2),tab97m(2,2),                                     
     & tab98s(2,2),tab98h(2,2),tab98m(2,2),                                     
     & tab99s(2,2),tab99h(2,2),tab99m(2,2),                                     
     & tab03s(2,2),tab03h(2,2),tab03m(2,2),                                     
     & tab09s(2,3),tab09h(2,3),tab09m(2,3),                                     
     & tab11s(2,6),tab11h(2,6),tab11m(2,6),                                     
     & tab15s(2,7),tab15h(2,7),tab15m(2,7)                                      
c Tax Recapture                                                                 
      dimension rmaxh(2011:last),rmaxs(2011:last),                              
     &          ragih(2011:last),ragis(2011:last),                              
     &          rateh(2011:last),rates(2011:last)                               
      dimension ma(7),br11(4,3),br15(4,2,3)
      dimension xmps(1991:last),                                                
     & phses(1997:2025),phseh(1997:2025),phsej(1997:2025)
     &,prop(1996:2025),ssblim(1985:last,2)                                      
     &,penlim(2019:2025,2),pded(2019:2025)                                      
      dimension ptc91s(2,6),ptc91h(2,6)                                 
      dimension ptcs(29),ptch(29),ptcj(29),ptcr(29),ptc(2,29)
      integer ptcdex
      dimension ptcdex(2000:last),ptcb(2,8)
      dimension staxpo(3,7)
      common/data51/d51
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)

      namelist/ct07/rate,taxbc,xtax,rtax,stax,brtax,amcred,rebate
     & ,excess,rebmax,frac
      data staxpo/
     1  56500d0,5000d0,200d0,  100500d0,5000d0,400d0,
     3  50250d0,2500d0,200d0,   78500d0,4000d0,320d0,
     5 100500d0,5000d0,400d0,   50250d0,2500d0,200d0,
     7 100500d0,5000d0,400d0/
c ptcdex, ptca from ctb.for,ctb.do in /home/taxsim/regtest
      data ptcdex/4*2,3*3,4,4*4,5,6,2*7,8*8,las*8/
      data ptcb/
     & 1.0410028d0, -65.138968d0,  1.0507408d0, -49.542833d0, 
     7 1.0604848d0, -34.202327d0,  1.0791976d0,  16.83212d0, 
     3 1.1202003d0, -48.306848d0,  1.1608229d0, -83.889885d0, 
     4 1.2011865d0, -114.86385d0,  1.2400204d0, -66.057765d0/
      dimension d(255),c(255)                                           
      double precision inctax,mill                                              
      integer sep                                                               
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amtplus,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      data pded/.14d0,.28d0,.42d0,4*1d0/
      data ssblim/                                                              
     s  34*50000.d0,5* 75000.d0,75000d0,                                                
     m  34*60000.d0,5*100000.d0,100000d0/                                                
      data penlim/                                                              
     1  7* 75000.d0,                                                            
     2  7*100000.d0/                                                            
                                                                                
      data phses /3*52500.d0,53500.d0,3*54500.d0,3*55000.d0, 55500.d0,          
     &         5*56500.d0,60500.d0,  62500.d0,  47500.d0,10*49500.0d0/          
c CT-1040 Property Tax Credit Table, corrected 3/21/16 for 2015.
      data phseh /18* 78500.d0,11*54500.d0/
      data phsej /18*100500.d0,11*70500.d0/
      data xmps/
     1   9*12000d0,12250d0,12750d0,  12500d0,4*12625d0,12750d0,
     9   4*13000d0,13500d0,14000d0,2*14500d0,8*15000d0,
     4   las*15000d0/
c replace old rmax (benefit recovery) code.
      data ma/1,2,1,3,1,1,1/
      data br11/
     u 200000d0, 75d0, 5000d0,2250d0,
     j 400000d0,150d0,10000d0,4500d0, 
     h 320000d0,120d0, 8000d0,3600d0/
      data br15/
     u 200000d0, 90d0, 5000d0,2700d0,
     1 500000d0, 50d0, 5000d0, 450d0,
     j 400000d0,180d0,10000d0,5400d0,
     21000000d0,100d0,10000d0, 900d0,
     h 320000d0,140d0, 8000d0,4200d0,
     3 800000d0, 80d0, 8000d0, 720d0/
      
      data rmaxs/4*2250.d0,9*3150.d0,las*3150.d0/                                           
      data rmaxh/4*3600.d0,9*4920.d0,las*4920.d0/                                           
      data ragis/5*200000.d0,8*200000.d0,las*200000d0/                                                  
      data ragih/5*320000.d0,8*320000.d0,las*320000d0/                                                  
      data rateh/4*.015d0,9*.0175d0,las*.0175d0/                                            
      data rates/4*.015d0,9*.0180d0,las*.0180d0/                                            
c CT-1040 TCS Table B, inclusive upper limits through 1994.
      data ptc91s/12000d0,1d0,15000d0,.75d0,20000d0,.35d0,
     &            25000d0,.15d0,48000d0,.10d0,1d20,0d0/
      data ptc91h/19000d0,1d0,24000d0,.75d0,34000d0,.35d0,
     &            44000d0,.15d0,74000d0,.10d0,1d20,0d0/
c arrays for Tax Table B since 1995 :Personal Tax Credit Percentages            
      data ptcr/1.d0,.75d0,.70d0,.65d0,.60d0,          
     &         .55d0,.5d0 ,.45d0,.40d0,.35d0,          
     &         .30d0,.25d0,.20d0,.15d0,.14d0,          
     &         .13d0,.12d0,.11d0,.10d0,.09d0,          
     &         .08d0,.07d0,.06d0,.05d0,.04d0,          
     &         .03d0,.02d0,.01d0,.00d0/                    
      data ptcs/12000.d0,15000.d0,15500.d0,16000.d0,16500.d0,                   
     &          17000.d0,17500.d0,18000.d0,18500.d0,20000.d0,                   
     &          20500.d0,21000.d0,21500.d0,25000.d0,25500.d0,                   
     &          26000.d0,26500.d0,27000.d0,48000.d0,48500.d0,                   
     &          49000.d0,49500.d0,50000.d0,50500.d0,51000.d0,                   
     &          51500.d0,52000.d0,52500.d0,1.e20/                               
      data ptch/19000.d0,24000.d0,24500.d0,25000.d0,25500.d0,                   
     &          26000.d0,26500.d0,27000.d0,27500.d0,34000.d0,                   
     &          34500.d0,35000.d0,35500.d0,44000.d0,44500.d0,                   
     &          45000.d0,45500.d0,46000.d0,74000.d0,74500.d0,                   
     &          75000.d0,75500.d0,76000.d0,76500.d0,77000.d0,                   
     &          77500.d0,78000.d0,78500.d0,1.e20/                               
      data ptcj/24000.d0,30000.d0,30500.d0,31000.d0,31500.d0,                   
     &          32000.d0,32500.d0,33000.d0,33500.d0,40000.d0, 
     &          40500.d0,41000.d0,41500.d0,50000.d0,50500.d0, 
     &          51000.d0,51500.d0,52000.d0,96000.d0,96500.d0, 
     &          97000.d0,97500.d0,98000.d0,98500.d0,99000.d0, 
     &          99500.d0,100000.d0,100500.d0,1.e20/
c  for 1996 year                                                                
      data tab96s/2250.0d0,3.0d0,1.e20,4.50d0/                                  
      data tab96h/3500.0d0,3.0d0,1.e20,4.50d0/                                  
      data tab96m/4500.0d0,3.0d0,1.e20,4.50d0/                                  
c  for 1997 year                                                                
      data tab97s/ 6250.0d0,3.0d0,1.e20,4.50d0/                                 
      data tab97h/10000.0d0,3.0d0,1.e20,4.50d0/                                 
      data tab97m/12500.0d0,3.0d0,1.e20,4.50d0/                                 
c  for 1998 year                                                                
      data tab98s/ 7500.0d0,3.0d0,1.e20,4.50d0/                                 
      data tab98h/12000.0d0,3.0d0,1.e20,4.50d0/                                 
      data tab98m/15000.0d0,3.0d0,1.e20,4.50d0/                                 
c  for 1999 year                                                                
      data tab99s/10000.0d0,3.0d0,1.e20,4.50d0/                                 
      data tab99h/16000.0d0,3.0d0,1.e20,4.50d0/                                 
      data tab99m/20000.0d0,3.0d0,1.e20,4.50d0/                                 
c  for 2003-2008 year                                                           
      data tab03s/10000.0d0,3.0d0,1.e20,5.0d0/                                  
      data tab03h/16000.0d0,3.0d0,1.e20,5.0d0/                                  
      data tab03m/20000.0d0,3.0d0,1.e20,5.0d0/                                  
c  for 2009-2010 year                                                           
      data tab09s/10000.0d0,3.0d0, 500000.0d0,5.0d0,1.e20,6.50d0/               
      data tab09h/16000.0d0,3.0d0, 800000.0d0,5.0d0,1.e20,6.50d0/               
      data tab09m/20000.0d0,3.0d0,1000000.0d0,5.0d0,1.e20,6.50d0/               
c  for 2011-2014 year                                                           
      data tab11s/10000.0d0,3.0d0, 50000.0d0,5.0d0,100000.0d0,5.50d0,           
     &           200000.0d0,6.0d0,250000.0d0,6.5d0,1.e20,6.7d0    /             
      data tab11h/16000.0d0,3.0d0, 80000.0d0,5.0d0,160000.0d0,5.50d0,           
     &           320000.0d0,6.0d0,400000.0d0,6.5d0,1.e20,6.7d0    /             
      data tab11m/20000.0d0,3.0d0,100000.0d0,5.0d0,200000.0d0,5.5d0,            
     &           400000.0d0,6.0d0,500000.0d0,6.5d0,1.e20,6.7d0   /              
c  for 2015+ year                                                               
      data tab15s/10000.0d0,3.0d0, 50000.0d0,5.0d0,100000.0d0,5.50d0,           
     &           200000.0d0,6.0d0,250000.0d0,6.5d0,500000.0d0,6.90d0,           
     &                1.e20,6.99d0    /                                         
      data tab15h/16000.0d0,3.0d0, 80000.0d0,5.0d0,160000.0d0,5.50d0,           
     &           320000.0d0,6.0d0,400000.0d0,6.5d0,800000.0d0,6.90d0,           
     &                1.e20,6.99d0    /                                         
      data tab15m/20000.0d0,3.0d0,100000.0d0,5.0d0, 200000.0d0,5.5d0,           
     &           400000.0d0,6.0d0,500000.0d0,6.5d0,1000000.0d0,6.9d0,           
     &                1.e20,6.99d0   /                                          
c maximum property tax credit allowed                                           
      data prop/100.0d0,  215.0d0,350.0d0,425.0d0,3*500.0d0,3*350.0d0,          
     &        5*500.0d0,5*300.0d0,6*200.0d0,4*300.d0/                                   
c PA 77-370, sec. 10. FY 1978 CT State Budget, PDF p. 30.
      data tab/  19999.0d0, 0.0d0, 21999.0d0, .01d0 ,                           
     &           23999.0d0, .02d0, 27999.0d0, .03d0 ,                           
     &           29999.0d0, .04d0, 34999.0d0, .06d0 ,
     &           39999.0d0, .07d0, 49999.0d0, .075d0,
     &           99999.0d0, .08d0,    1.e20 , .09d0 /                           
      data tab84/49999.0d0, 0.0d0, 59999.0d0, .06d0 ,                           
     &           69999.0d0, .08d0, 79999.0d0, .1d0  ,                           
     &           99999.0d0, .12d0,     1.e20, .13d0 /                           
      data tab85/49999.0d0, 0.0d0, 53999.0d0, .01d0,                            
     &           57999.0d0, .02d0, 61999.0d0, .03d0,                            
     &           65999.0d0, .04d0, 69999.0d0, .05d0,                            
     &           73999.0d0, .06d0, 77999.0d0, .07d0,                            
     &           81999.0d0, .08d0, 85999.0d0, .09d0,                            
     &           89999.0d0, .10d0, 99999.0d0, .12d0,                            
     &           1.e20    , .13d0/                                              
      data tab86/53999.0d0, 0.0d0, 57999.0d0, .01d0,                            
     &           61999.0d0, .02d0, 65999.0d0, .03d0,                            
     &           69999.0d0, .04d0, 73999.0d0, .05d0,                            
     &           77999.0d0, .06d0, 81999.0d0, .07d0,                            
     &           85999.0d0, .08d0, 89999.0d0, .09d0,                            
     &           99999.0d0, .11d0,  1.e20   , .12d0/                            
      data tab89/53999.0d0, 0.0d0,  55999.0d0, .01d0,                           
     &           57999.0d0, .02d0,  59999.0d0, .03d0,                           
     &           61999.0d0, .04d0,  65999.0d0, .05d0,                           
     &           69999.0d0, .06d0,  73999.0d0, .07d0,                           
     &           77999.0d0, .08d0,  81999.0d0, .09d0,                           
     &           85999.0d0, .10d0,  89999.0d0, .11d0,                           
     &           99999.0d0, .13d0,  1.e20    , .14d0/                           
      data tab91/53999.0d0, 0.0d0  , 55999.0d0, .0075d0,                        
     &           57999.0d0, .015d0 , 59999.0d0, .020d0 ,                        
     &           61999.0d0, .0275d0, 65999.0d0, .035d0 ,                        
     &           69999.0d0, .04d0  , 73999.0d0, .0475d0,                        
     &           77999.0d0, .055d0 , 81999.0d0, .06d0  ,                        
     &           85999.0d0, .0675d0, 89999.0d0, .075d0 ,                        
     &           99999.0d0, .0875d0,  1.e20   , .095d0/                         
      data reic/
     & 2*.3d0,.25d0,3*.275d0,4 *.23d0,2*.305d0,3*.4d0/                        
      rt  = 0.                                                                
      mst = int(d(2))        
      mstat=mst                                                
      stax=0d0
      xtax=0d0
      rtax=0d0
      sep = 1                                                                   
      divtax=0d0
      cgtax=0d0
      brtax=0d0
      amt=0d0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c  AGI                                                                          
      subrac=d(22)+xif(law.le.1993,d(26))                                 
      if(law.ge.2021.and.int(extnd(49)).eq.22) subrac=0d0
      agi=c(2)
      ctdiv=d(12)
      ifedyr=int(d(101))
c The CLI adds .001 to dividends. Law79 already removed it
c from federal AGI. Option 49 can suppress dividends entirely.
      if(law.le.1991.and..not.ispuf) ctdiv=ctdiv-.001d0
      if(law.le.1990.and..not.ispuf) then
         if(ifedyr.ge.1987.and.c(4).eq.d(12)) agi=agi-.001d0
      endif
      mill=0d0
      if(law.ge.1991.and..not.ispuf.and.int(extnd(49)).ne.12.and.
     &   ifedyr.ge.1987.and.ifedyr.ne.2001.and.ifedyr.ne.2002)
     &   mill=min(.001d0,max(0d0,c(4)))

c Schedule 394 line 3 excludes benefits. Ordinary CT income
c includes the full federal amount in 1991-93. Remove the marker
c and its effect on taxable benefits once, before either tax.
      ssinc=c(79)
      if(in(law,1991,1999)) then
         aginoss=agi-mill-ssinc
c Only the early federal returns preserve provisional income
c in c(152) through the state call. Tax01 reuses that slot.
         if(in(ifedyr,1987,2000)) then
            call agiclean(d,ifedyr,mill,agi)
         else
            agi=agi-mill
         endif
         ssinc=agi-aginoss
         mill=0d0
      endif
      fagi=agi
      if(law.ge.1991) agi=agi-subrac

c CT-1040 line 48b. Apply the year's pension percentage only
c below the federal AGI limit, before any state subtractions.
      pension=d(72)+d(20)
      if(pension.gt.0d0.and.law.ge.2019) then
         npens=1
         if(mst.eq.2.or.mst.eq.5) npens=2
         if(fagi-mill.lt.penlim(law,npens))
     &      agi=agi-pded(law)*pension
      endif

      nssb=1
      if(mst.eq.2.or.mst.eq.4.or.mst.eq.7.or.mst.eq.5) nssb=2
      if(in(law,1985,1990)) then
         agi=agi-c(79)
      elseif(ssinc.gt.0d0.and.law.ge.1994) then
c PA 99-173 introduced the full exclusion below the AGI limit.
         if(law.ge.1999.and.fagi.lt.ssblim(law,nssb)) then
            agi=agi-ssinc
         elseif(law.le.1999) then
c 1994 CT-1040 line 36. Compute I from G and H even when
c option 79 starts from a pre-1994 return with no c(218).
c K is the 1993 taxable amount. PA 97-309 halves it in 1998.
            ssbase=filing(mst,25000.,32000.,25000.,0.)
            if(mst.eq.5) ssbase=25000d0
            excess=max(0d0,aginoss+.5d0*d(91)-ssbase)
            ssk=.5d0*min(d(91),excess)
            if(law.ge.1998) ssk=.5d0*ssk
c Line M subtracts only the excess of L over K.
            agi=agi-max(0d0,ssinc-ssk)
         elseif(c(203).gt.0d0) then
            xf=max(0d0,ssinc-.25d0*min(d(91),c(218)))
            agi=max(0d0,agi-xf)
         endif
      endif

c Later schedules use marker-free AGI for their band tests.
      agim=agi-mill
      if(int(extnd(88)).gt.0) then
         recagi=anint(100d0*agim)/100d0
      else
         recagi=agim
      endif

c Exemptions
c CGS 12-506c (as amended in 1975) gives each resident filer $100,
c including dependents, plus $100 each for age 65+ and blindness.
c https://www.cga.ct.gov/current/pub/chap_224.htm#sec_12-506c
c 1991 CT-1040, Schedule 394, lines 19-22 (PDF page 10).
c https://portal.ct.gov/-/media/DRS/Forms/1991Forms/CT1040pdf.pdf
      if(law.le.1991) then
         cgexemp=100d0*(max(1d0,d(7))+d(9)+d(10))
      endif
      if(law.le.1990) then
         exemp=cgexemp
      elseif(law.le.1994) then
c PA 91-3 sec. 53, Table A. Each started $1,000 costs $1,000
c in stepped mode. RUP keeps the phaseout linear by default.
         xmp=filing(mst,12000.,24000.,19000.,12000.)
         exemp=max(0d0,xmp-rup(recagi-2d0*xmp,1000d0))
      else
         if(mst.eq.2) then
            exemp=twn(24000d0-max(0d0,(agi-47000d0)),0d0,24000d0)
         elseif(mst.eq.4.or.mst.eq.7)then
            exemp=twn(19000d0-max(0d0,(agi-37000d0)),0d0,19000d0)
         elseif(mst.eq.3.or.mst.eq.6.and.law.ge.2000) then
            exemp=twn(12000d0-max(0d0,(agi-23000d0)),0d0,12000d0)
         else
            xmp = xmps(law)
            exemp = twn(xmp-max(0d0,(agi-2*xmp)),0.0d0,xmp)
         endif
      endif
      if(law.ge.2021) then
c Table A includes the upper end of each exemption band.
         if(mst.eq.1) then
            steps = rup(recagi-30.d3,1000.d0)
            exemp = max(0.d0,15.d3-steps)
         else if(mst.eq.2.or.mst.eq.5) then
            steps = rup(recagi-48.d3,1000.d0)
            exemp = max(0.d0,24.d3-steps)
         else if(sep.eq.2) then
            steps = rup(recagi-24.d3,1000.d0)
            exemp = max(0.d0,12.d3-steps)
         else
            steps = rup(recagi-38.d3,1000.d0)
            exemp = max(0.d0,19.d3-steps)
         endif
      endif
c The scheduled increases will resume beginning with the 2012 taxable year      
c (for Personal Exemptions and Credits)                                         
c                                                                               
c Cap Gains, Dividends, and Interest Liability                                  
      gain = max(c(6),0.0d0)                                               
c 1987-1988 Long-Term Capital Gains are reported at 100% in Federal tax returns,
c a 60% deduction is allowed at CT tax returns                                  
      if(law.eq.1987.or.law.eq.1988) then                                       
         if(d(68).le.0.and.gain.gt.0)gain=gain-.6d0*(d(70)+d(68))
         if(d(68).gt.0.and.d(70).gt.0) gain = gain - .6d0*d(70)
      endif                                                                     
      gain = gain +d(18)                                                     
      if(law.le.1988) then
        cgtax=max(0d0,(gain-exemp)*.07d0)
      else if(law.le.1990) then
        cgtax=max(0.0d0,(gain-exemp)*.07)                                       
      endif                                                                     
      divint=ctdiv+d(14)
c CGS 12-506 uses lower-inclusive, upper-exclusive AGI bands.
c Supply the whole dollars to cttab's inclusive upper limits.
c Preserve fractional cents. Scale roundoff by gross components
c since offsetting income and losses may dwarf net AGI.
      if(law.le.1991) then
         err=64d0*epsilon(agi)
c nlaw restores the suppressed slot before calling the state.
c Match the federal year even with option 79.
         iyear=int(d(101))
         i49=int(extnd(49))
         fd=d
         if(i49.gt.0.and.i49.le.255) fd(i49)=0d0
c Keep each spouse's wages, SE income and trial increments
c separate. Slot 17 has already combined psemp and ssemp.
         wscale=abs(x(11))+abs(x(12))
     &          +abs(d(85)-x(11))+abs(d(86)-x(12))
         sescale=abs(x(53))+abs(x(54))+abs(d(17)-(x(53)+x(54)))
         agiscale=abs(c(17))+sum(abs(fd(19:24)))+abs(fd(72))
         if(i49.ne.11) agiscale=agiscale+wscale
         if(c(78).gt.0d0) agiscale=agiscale+abs(fd(82))
         if(c(79).gt.0d0) agiscale=agiscale+abs(fd(91))
c 1981 combines interest and dividends before the exclusion.
         if((iyear.ne.1981.or.c(4).gt.0d0).and.i49.ne.14)
     &      agiscale=agiscale+abs(d(14))
         if(c(4).gt.0d0.and.i49.ne.12)
     &      agiscale=agiscale+abs(ctdiv)
c Count Schedule C and E terms until a limit replaces the sum.
         buscale=abs(fd(214))+abs(fd(215))
         if(i49.ne.17) buscale=buscale+sescale
         if(iyear.ge.1987.and.extnd(86).gt.0d0) then
            buscale=buscale+abs(fd(142))
         else
            buscale=buscale+abs(fd(213))+sum(abs(fd(74:78)))
            if(iyear.lt.1987) then
               buscale=buscale+abs(fd(73))
            else
               buscale=buscale+abs(c(151))
            endif
         endif
         if(i49.ne.79.and.(iyear.lt.1987.or.extnd(86).le.0d0)) then
            buscale=buscale+abs(x(17))
c Option 89 replaces 211/212 with state/rent and folds both
c into 79. Count each input once even if 49 drops one copy.
            if(extnd(89).gt.0d0) then
               buscale=buscale+abs(d(79)-(x(17)+x(3)+x(23)))
               fd(211)=d(211)
               fd(212)=d(212)
            else
               buscale=buscale+abs(d(79)-x(17))
            endif
         endif
         buscale=buscale+abs(fd(211))+abs(fd(212))
         if(iyear.ge.2021.and.c(226).gt.0d0) then
            buscale=abs(eblf(iyear,fd))
         endif
         agiscale=agiscale+buscale
c IRC 1211(b). A capped loss reaches AGI only at the
c allowed amount. Slot 18 bypasses the cap before 1987.
         cgscale=abs(fd(68))+abs(fd(70))
         if(iyear.ge.1997) cgscale=cgscale+abs(fd(18))
         cglim=3000d0/sep
         if(iyear.eq.1977) cglim=2000d0/sep
         if(iyear.lt.1987) cglim=min(cglim,max(0d0,c(65)))
         if(c(5).lt.0d0.and.c(6).le.-cglim) cgscale=abs(c(6))
         agiscale=agiscale+cgscale
         if(iyear.lt.1987) agiscale=agiscale+abs(fd(18))
c Keep genuine $.001 differences even with very large benefits
c or offsetting gains. Resolve dollar ties only in the lookup.
         agitol=min(.0005d0,err*agiscale)
         bandagi=agi
         if(law.eq.1991) bandagi=aginoss
         band=aint(bandagi)
         if(1d0-(bandagi-band).le.agitol) band=band+1d0
      endif
c Calculation of Tax
      if(law.lt.1983) then                                                      
         call cttab(tab  ,10,band,ctdiv,divtax,rt)
         taxinc = gain + ctdiv
         statax=cgtax+divtax
c June Sp. Sess. PA 83-1 applies to the full 1983 income year.
c CT FY 1984 budget, Revenue Changes p. 7 (dividends and interest).
      else if(law.le.1984) then
         call cttab(tab84,6,band,divint,divtax,rt)
         taxinc = gain + divint                                                 
         statax=cgtax+divtax                                                    
      else if(law.eq.1985) then                                                 
         call cttab(tab85,13,band,divint,divtax,rt)
         taxinc = gain + divint                                                 
         statax=cgtax+divtax                                                    
      else if(law.ge.1986.and.law.le.1988) then                                 
         call cttab(tab86,12,band,divint,divtax,rt)
         taxinc = gain + divint                                                 
         statax=cgtax+divtax                                                    
      else if(law.ge.1989.and.law.le.1990) then                                 
         call cttab(tab89,14,band,divint,divtax,rt)
         taxinc = gain + divint                                                 
         statax=cgtax+divtax                                      
      endif
c CGS 12-506(b), PA 80-76. The $10 test is on the combined tax.
      if(in(law,1980,1990)) then
         divscale=abs(ctdiv)
         if(law.ge.1983) divscale=divscale+abs(d(14))
         cgscale=0d0
         if(cgtax.gt.0d0) then
            cgscale=abs(d(18))+exemp
            if(c(6).gt.0d0) then
               cgscale=cgscale+abs(fd(68))+abs(fd(70))
c The state deduction also reads the restored slots directly.
               if(in(law,1987,1988)) then
                  if(i49.eq.68.and.d(68).le.0d0)
     &               cgscale=cgscale+abs(d(68))
                  if(i49.eq.70.and.(d(68).le.0d0.or.d(70).gt.0d0))
     &               cgscale=cgscale+abs(d(70))
               endif
            endif
         endif
         tol=.07d0*min(.0005d0,err*cgscale)
     &         +rt*min(.0005d0,err*divscale)
         if(10d0-statax.gt.tol) statax=0d0
      endif
c CGS 12-506(b), PA 85-455 and 85-159. Both waivers cover
c the combined tax and are cliffs even without option 88.
c The 1991 transition has a separate Schedule 394 and income tax.
      if(in(law,1985,1990)) then
         if(.not.ctfile(law,fd,c,fagi,agitol)) statax=0d0
c DRS Bulletin 18. Remove the gain included in federal AGI
c before Connecticut's 1987-88 deduction and $100 exemptions.
c Law79 also includes 40% of separate gain distributions.
         fedgain=max(0d0,c(6))
         if(ifedyr.lt.1987) fedgain=fedgain+.4d0*max(0d0,fd(18))
         if(d(9).gt.0d0.and.10000d0-(agi-fedgain).gt.agitol)
     &      statax=0d0
      endif
      if(law.ge.1991) then
         taxinc= max(0.0d0,agi - exemp)
         if(law.le.1995) then
            rt=.045d0
            if(law.eq.1991) rt=.015d0
            xtax = taxinc * rt                                                  
         elseif(law.eq.1996) then                                               
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)                                
     & call look(tab96s,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.4.or.mst.eq.7)                                            
     & call look(tab96h,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.5.or.mst.eq.2)                                            
     & call look(tab96m,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
         elseif(law.eq.1997) then                                               
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)                                
     & call look(tab97s,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.4.or.mst.eq.7)                                            
     & call look(tab97h,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.5.or.mst.eq.2)                                            
     & call look(tab97m,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
         elseif(law.eq.1998) then                                               
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)                                
     & call look(tab98s,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.4.or.mst.eq.7)                                            
     & call look(tab98h,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.5.or.mst.eq.2)                                            
     & call look(tab98m,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
         elseif(law.ge.1999.and.law.le.2002) then                               
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)                                
     & call look(tab99s,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.4.or.mst.eq.7)                                            
     & call look(tab99h,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.5.or.mst.eq.2)                                            
     & call look(tab99m,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)
         elseif(law.ge.2003.and.law.le.2008) then                               
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)                                
     & call look(tab03s,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.4.or.mst.eq.7)                                            
     & call look(tab03h,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.5.or.mst.eq.2)                                            
     & call look(tab03m,taxinc,2,n,xtax,1.0d00,0.0d0,rt,d)                   
         elseif(law.ge.2009.and.law.le.2010) then                               
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)                                
     & call look(tab09s,taxinc,3,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.4.or.mst.eq.7)                                            
     & call look(tab09h,taxinc,3,n,xtax,1.0d00,0.0d0,rt,d)                   
            if(mst.eq.5.or.mst.eq.2)                                            
     & call look(tab09m,taxinc,3,n,xtax,1.0d00,0.0d0,rt,d)                   
         elseif(law.ge.2011) then                                               
            if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                           
              if(law.le.2014) then                                              
       call look(tab11s,taxinc,6,n,xtax,1.0d00,0.0d0,rt,d)                   
              else                                                              
       call look(tab15s,taxinc,7,n,xtax,1.0d00,0.0d0,rt,d)  
              endif                                                             
c 2011 3% tax rate phase out add-back - stax
c              stax1=filing(mstat,56500.,100500.,78500.,50250.)
c              stax2=filing(mstat,200.,400.,320.,200.)
c              stax = min(stax2,.004*max(0.0d0,agi-stax1))          
              if(mst.eq.1) then
        stax = min(200.0d0,20*max(0.0d0,agi - 51250.d0)/5000.d0)
        if(law.ge.2021) then
           steps = rup(recagi-56500.d0,5000.d0)/5000.d0
           stax = min(200.d0, 20.d0 * steps)
        endif
              else
        stax = min(200.0d0,.03*1000*max(0.0d0,agi - 56200.d0)/2500.d0)
        if(sep.eq.2.and.law.ge.2021) then
           steps=rup(recagi-staxpo(1,mst),staxpo(2,mst))
           stax=min(staxpo(3,mst),20*steps/staxpo(2,mst))
        endif
              endif
c 2011+ Tax Recapture for Taxpayers with Higher AGI - rtax                      
        rtax1 = min(rates(law)*max(0.d0,agi-ragis(law)),rmaxs(law))
        if(mst.eq.4) then 
          rtax=rup(rtax1,70d0)
        else
          rtax=rup(rtax1,90d0*max(1d0,d(7)))
        endif
            endif                                                               
            if(mst.eq.4.or.mst.eq.7) then                                       
              if(law.le.2014) then                                              
                call look(tab11h,taxinc,6,n,xtax,1.0d00,0.0d0,rt,d)          
              else                                                              
                call look(tab15h,taxinc,7,n,xtax,1.0d00,0.0d0,rt,d)      
              endif              
c 2011 3% tax rate phase out add-back - stax                                    
        stax=(staxpo(3,mst)/10d0)*(agi-staxpo(1,mst))/staxpo(2,mst)
        stax=twn(stax,0d0,staxpo(3,mst))
        if(law.ge.2021) then
           steps = rup(recagi-78500.d0,4000.d0)/4000.d0
           stax = min(320.d0, 32.d0 * steps)
        endif
c 2011 Tax Recapture for Taxpayers with Higher AGI - rtax                       
        rtax = min(rateh(law)*max(0.d0,agi-ragih(law)),rmaxh(law))
            endif              
            if(mst.eq.5.or.mst.eq.2) then                                       
              if(law.le.2014) then                                              
                call look(tab11m,taxinc,6,n,xtax,1.0d00,0.0d0,rt,d)          
              else                                                              
                call look(tab15m,taxinc,7,n,xtax,1.0d00,0.0d0,rt,d)
              endif             
c 2011 3% tax rate phase out add-back - stax                                    
              stax = min(400.0d0,.03*2000*max(0.0d0,agi - 100500)/5000)         
              if(law.ge.2021) then
                 steps=rup(recagi-100500.d0,5000.d0)
                 stax=min(400.d0,40*steps/5000.d0)
              endif
c 2011 Tax Recapture for Taxpayers with Higher AGI - rtax                       
              rtax = min(rates(law)*max(0.0d0,agi-2*ragis(law)),                
     &       2*rmaxs(law))      
            endif                                                               
         endif                                                                  
      endif
      m=ma(int(d(2)))
      brtax=0d0
      if(in(law,2011,2014)) then 
         steps=max(0d0,ceil((recagi-br11(1,m))/br11(3,m)))
         brtax=min(br11(4,m),steps*br11(2,m))
      elseif(law.ge.2015) then 
         do i=1,2
            steps=max(0d0,ceil((recagi-br15(1,i,m))/br15(3,i,m)))
            brtax=brtax+min(br15(4,i,m),steps*br15(2,i,m))
         enddo
      endif
c 2019 CT-1040 instructions p. 17 and TCS line 4. Enter the
c initial tax in whole dollars before adding Table D recapture.
      if(law.eq.2019.and.int(extnd(88)).eq.1) xtax=anint(xtax)
      xtax=xtax+stax+brtax
c Personal Tax Credits                                                          
c credp - fraction rate---
      ptc(2,:)=ptcr(:)
      credp = 0.                                                                
      if(in(law,1991,1994)) then                                     
c PA 91-3 sec. 54. Joint limits are twice single limits.
         ptcagi=recagi
         if(mst.eq.4.or.mst.eq.7) then
            ptc(:,1:6)=ptc91h
         else
            ptc(:,1:6)=ptc91s
            if(mst.eq.2.or.mst.eq.5) ptcagi=ptcagi/2d0
         endif
c The 1991 default interpolates at the first whole dollar of
c each new band. Keep its dollar offset.
         if(law.eq.1991.and.int(extnd(88)).eq.0) then
            credp=tablki(ptc,6,ptcagi-1d0,d)
         else
c TABLK3 interpolates declining credits in the default mode.
c Its strict comparison must include each exact upper endpoint.
            credp=tablk3(ptc,6,nearest(ptcagi,-1d0),d)
         endif
      elseif(in(law,1995,1999)) then
         if(mst.eq.1.or.sep.eq.2) then
            ptc(1,:) = ptcs(:)                                  
         else if(mst.eq.4.or.mst.eq.7) then                                    
            ptc(1,:) = ptch(:)                                                  
         else                                                                  
            ptc(1,:) = ptcj(:)                                                  
         endif     
         credp=tablki(ptc,29,agi-.002d0,d)
      elseif(law.ge.2000) then 
         if(mst.eq.1) then 
            indx=ptcdex(law)
            ptc(1,:)=(ptcb(1,indx)*ptcs(:)+ptcb(2,indx))
            credp=tablki(ptc,29,agi-.002d0,d)
         elseif(mst.eq.4.or.mst.eq.7) then
            ptc(1,:)=ptch(:)
            credp=tablki(ptc,29,agi-.002,d)
         elseif(sep.eq.2) then
            ptc(1,:)=ptcs(:)
            credp=tablki(ptc,29,agi-.002,d)
         else 
            ptc(1,:)=ptcj(:)
            credp=tablki(ptc,29,agi-.002,d)
         endif
      endif
      if(law.ge.1991) then
         ytax=xtax*credp
         inctax=xtax-ytax
         statax=inctax
      endif
      if(law.eq.1991) then
c Schedule 394. Only the investment tax is subject to the
c filing and senior exceptions. Line 3 excludes taxable benefits.
         if(ctfile(law,fd,c,fagi,agitol).and.
     &      (d(9).eq.0d0.or.10000d0-(aginoss-gain).le.agitol)) then
            call cttab(tab91,14,band,divint,divtax,divrate)
c Lines 20-24. The cap uses line 1, including taxable benefits.
            cgcents=max(0d0,min(3.4d0*fagi,4.75d0*(gain-cgexemp)))
c Line 25 adds the rounded entries. Allow for binary roundoff
c at a half cent, e.g. $22 of interest at 0.75%.
            divcents=100d0*divtax
            sch394=anint(divcents+err*divcents)
     &            +anint(cgcents+err*cgcents)
            if(sch394.ge.1000d0) then
c Retain fractional cents for marginal rates (including the
c 3.4% cap) when they round to the same line 25 amount.
               raw=divcents+cgcents
               if(anint(raw+err*raw).eq.sch394) sch394=raw
               statax=statax+sch394/100d0
            endif
         endif
c At a half cent the return rounds up, CSV would round to even.
         cents=100d0*statax
         if(abs(mod(cents,1d0)-.5d0).le.err*cents)
     &      statax=nearest(anint(2d0*cents)/200d0,1d0)
      endif
c---------------------------  
      amcred =0.
      xprefs=0d0                                                                
      if(law.ge.1993.and.c(70).gt.0.d0) then                               
         xprefs=c(69)-subrac                                               
         if(mst.eq.3.or.mst.eq.6.and.xprefs.gt.165000.) then                    
           if(xprefs.gt.255000.)then                                            
             xprefs=xprefs+22500.                                               
           else                                                                 
             xprefs=xprefs+.25*(xprefs-165000.)                                 
           endif                                                                
         endif                                                                  
         xemp=sorm(mst,33750.0d0,45000.0d0/sep)                                 
         xln9=max(0.0d0,xprefs-sorm(mst,112500.0d0,150000.0d0/sep))*.25         
         xemp=max(0.0d0,xemp-xln9)                                              
         xln11=max(0.0d0,xprefs-xemp)
         if(xln11.gt.0.) then                                                   
           if(xln11.gt.(175000.d0/sep)) then                                    
             xln12=(45500.d0/sep)+(xln11-175000.d0/sep)*.28 -                   
     &       xif(law.ge.1994,3500.0d0/sep)                                      
           else                                                                 
             xln12=xln11*.26                                                    
           endif                                                                
           if(law.le.1993) then                                                 
             amt=max((xln12*.23)-statax,0.0d0)                                  
           else if(law.ge.1994) then                                            
c             amt=max(min(xln12*.19,xprefs*.05)-inctax,0.0d0)                   
             amt=max(min(xln12*.19,xprefs*.05)-statax,0.0d0)                   
c amcred - Adjusted Net Connecticut Minimum Tax Credit since 1994               
c line 7 Form CT-1040 in 1994                                                   
             amcred = min(xln12*.19,max(-amt,0.0d0))                
             if(law.gt.2012) then                                               
              d22 = d(22)                                                    
              d(22) = 0.d0                                                   
              call nlaw(d,law)                                               
              d(22) = d22
              tamt = c(88) + c(89)                                    
              amt1 = .19*(tamt - d(163))                                     
              amt2 = .055*c(69)                                            
              amtfin = min(amt1,amt2)                                           
              amt = max(0.d0,statax-amtfin)                                     
              amcred = min(xln12*.19,amt)
              call nlaw(d,law)                                                    
             endif                                                              
           endif                                                                
         else                                                                   
           amt=0.                                                               
         endif                                                                  
         statax = max(statax - amcred,0.0d0)            
         statax=  max(statax + amt   ,0.0d0)
      endif  
      taxbc=statax
      amtplus=amt+stax+brtax
c Credit for property taxes paid on your primary residence and/or               
c motor vehicle : since 1996 year and not more than $100                        
c $500 in 2000, $425 in 1999, $350 in 1998, $215 in 1997                        
c CGS 12-704c credits local property tax paid on the home.
      pcred = 0.d0                                                              
      if(law.eq.1996)  then                                                     
         pcred = min(prop(law),d51)
c Credit for property taxes paid is subject to limitations since 1997           
      elseif(law.ge.1997) then 
         pcred=min(prop(law),d51)
c The table puts a surviving spouse in the joint column. The reader
c maps one with children to head of household.
         ipc=mst
         if(isexe.and.mst.eq.4.and.x(4).eq.5d0) ipc=2
         if(ipc.eq.1) then                                                       
            phse = phses(law)                                                    
         elseif(ipc.eq.4.or.ipc.eq.7) then                                      
            phse = phseh(law)                                                    
         else                                                                    
            phse = phsej(law)/sep                                                
         endif                                                                   
c CGS 12-704c(c): separate returns have half the joint threshold and
c half the joint $10,000 phase-out band width; upper ends are inclusive.
         agix = max(0.0d0,recagi)                                                
         width = 10000.d0/sep
         bands = max(0.d0,agix-phse)/width
         steps = ceil(bands)
c SN 2011(12), p. 3 increased the reduction per band.
         phrate = .15d0
         if(law.le.2010) phrate = .10d0
         pct = min(1.d0,phrate*steps)
c The table's last band ends the credit once it starts: the 10th
c through 2010, the 7th from 2011. Fractional bands stop there too.
         if(law.le.2010.and.bands.gt.9.d0) pct = 1.d0
         if(law.ge.2011.and.bands.gt.6.d0) pct = 1.d0
c 1998 CT-1040, p. 22. SN 2003(21) ended the $100 exclusion.
         phbase = pcred
         if(law.le.2002) phbase = max(0.d0,pcred-100.d0)
         pcred = pcred - pct*phbase
      endif                                                                    
c In 2017-2021 the property credit requires a filer aged 65
c or older or a dependent claimed on the federal return.
c PA 22-118, section 408, ends that restriction after 2021
c and raises the cap to $300 beginning in 2022.
      if(law.ge.2017.and.law.le.2021) then
         if(d(8).lt.1.d0.and.d(9).lt.1.d0) pcred = 0.d0                   
      endif                                                                     
      statax=max(0.0d0,statax-pcred)

c New in 2011 - Connecticut EITC - disq same as federal                                               
      earncr = 0.                                                               
      if(law.ge.2011) then                                                      
         earncr = reic(law)*c(59)                                          
      endif       
      statax = statax - earncr  
      credit = pcred + amcred + earncr
      ctc = 0.d0
      rebate=0.d0
      if(law.ge.2021) then
c PA 22-118 sec. 411 uses federal AGI and filing status.
c The reader maps a surviving spouse with children to head.
         irb=mst
         if(isexe.and.mst.eq.4.and.x(4).eq.5d0) irb=5
         rebmax=filing(irb,100000.,200000.,160000.,100000.)
c DRS TSSB 2022-5, Q14 includes dependents through age 18.
         rebate=min(3,ndeplt(19,d))*250d0
         rbagi=cleanfagi(d,c)
         if(int(extnd(88)).eq.1) rbagi=anint(100d0*rbagi)/100d0
         excess=max(0d0,rbagi-rebmax)
         frac=max(0d0,1-ceil(excess/1000d0)/10d0)
         rebate=frac*rebate
         rebate=rebatef(rebate,law,2021,2022)
      endif
      statax=statax-rebate
      if(int(extnd(30)).eq.107) write(*,ct07)
      return                                                                    
      end                                                                       

      logical function ctfile(law,d,c,fagi,tol)
c CT DRS Bulletin 18 and TSSN-29, questions 1 and 17.
c Compare federal AGI to the Form 1040 filing level.
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      double precision levels(10,1985:1991)
c IRS 1040 instructions, Who Must File (1985-86 p. 3,
c 1987-89 pp. 4-5, 1990 pp. 6-7, 1991 pp. 7-8). Single, joint, head,
c separate, then 65+ single, joint (one), head, joint (both),
c then qualifying surviving spouse (under 65, 65+).
      data levels/
     & 3430,5620,3430,1040,4470,6660,4470,7700,4580,5620,
     & 3560,5830,3560,1080,4640,6910,4640,7990,4750,5830,
     & 4440,7560,4440,1900,5650,9400,7050,10000,5660,7500,
     & 4950,8900,6350,1950,5700,9500,7100,10100,6950,7550,
     & 5100,9200,6550,2000,5850,9800,7300,10400,7200,7800,
     & 5300,9550,6800,2050,6100,10200,7600,10850,7500,8150,
     & 5550,10000,7150,2150,6400,10650,8000,11300,7850,8500/
c Other filing requirements. AMT or either spouse's net
c Schedule SE earnings (sstax applies .9235 starting in 1990).
      ctfile=.true.
      if(c(70).gt.0d0.or.anint(100d0*max(c(219),c(220)))
     &   .ge.40000d0) return
      mst=int(d(2))
c The CSV reader maps a surviving spouse with a child to head.
      if(isexe.and.mst.eq.4.and.x(4).eq.5d0) mst=5
      icol=int(filing(mst,1.,2.,3.,4.))
      if(d(9).gt.0d0.and.icol.ne.4) icol=icol+4
      if(mst.eq.2.and.d(9).eq.2d0) icol=8
      if(mst.eq.5) icol=9+min(1,int(d(9)))
      cutoff=levels(icol,law)
      if(law.eq.1987.and.d(9).eq.0d0.and.d(10).gt.0d0) then
         cutoff=filing(mst,4900.,8800.,6300.,1900.)
         if(mst.eq.5) cutoff=6900d0
      endif
      base=fagi
c Remove any effect of the dividend marker on taxable benefits.
      if(law.le.1990.and.d(101).ge.1987.and.c(79).gt.0d0)
     &   call agiclean(d,int(d(101)),off,base)
      ctfile=cutoff-base.le.tol
      if(d(105).eq.0d0) return
      if(law.le.1986) then
c A dependent also files at $1,040/$1,080 of unearned income
c before the former section 1202 capital gain deduction.
         unearned=c(4)+d(14)+c(78)+c(79)+max(0d0,d(18))
     &      +max(0d0,d(68))+max(0d0,d(70))+sum(max(0d0,d(19:24)))
     &      +sum(max(0d0,d(72:79)))+max(0d0,d(213))
         if(levels(4,law)-unearned.le.tol) ctfile=.true.
      else
c A dependent with investment tax has unearned income. Chart B
c requires more than $500 total ($550 in 1991). The senior
c waiver already covers the higher threshold for age 65+.
         cutoff=500d0
         if(law.eq.1991) cutoff=550d0
         ctfile=base-cutoff.gt.tol
      endif
      end

      subroutine cttab(tab,n,agi,div,statax,rate)                               
      implicit double precision (A-H,O-Z)                                       
      dimension tab(2,n)                                                        
      statax=0.                                                                 
      do 10 i=1,n                                                               
      rt=tab(2,i)                                                               
      if(rt.ge..15) then                                                        
        write(0,*)'TAX RATE ERROR IN CTTAX'                                     
      continue                                                                  
      endif                                                                     
      if(agi .le. tab(1,i)) goto 20                                             
10    continue                                                                  
      i=n                                                                       
20    continue   
      statax=statax+(rt*div)                                                    
      rate=rt                                                                   
      rebate=0.d0
      return                                                                    
      end                                                                       
