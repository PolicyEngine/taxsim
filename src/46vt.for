      subroutine vttax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then 
         call vttax77(d,c,statax,law)
      else
         call vttax22(d,c,statax,law) 
      endif
      return
      end

c Vermont IN-111 line 8, Tax Rate Schedules X, Y-1, Y-2 and Z.
c Each pair gives the lower limit and the printed base tax.
      subroutine vtrates(d,c,law,mst,taxinc,tax,rt)
      implicit none
      integer law,mst,col,i
      double precision d(255),c(255),taxinc,tax,rt,filing
      double precision sched(2,5,4,2021:2025),rate(5)
      double precision x,limit,wcent,wdollar,cleanfagi,rndup
      double precision dummy(13),extnd(0:100)
      common /psubr/ dummy,extnd
      logical form
      data rate/.0335d0,.066d0,.066d0,.076d0,.0875d0/
      data sched/
     & 0,0,40950,1372,75000,3619, 99200,5216,206950,13405,
     & 0,0,68400,2291,75000,2727,165350,8690,251950,15272,
     & 0,0,34200,1146,75000,3839, 82675,4345,125975, 7636,
     & 0,0,54850,1837,75000,3167,141700,7570,229450,14239,
     & 0,0,42150,1412,75000,3580,102200,5375,213150,13808,
     & 0,0,70450,2360,75000,2660,170300,8950,259500,15729,
     & 0,0,35225,1180,75000,3805, 85150,4475,129750, 7865,
     & 0,0,56500,1893,75000,3114,145950,7796,236350,14667,
     & 0,0,45400,1521,75000,3475,110050,5788,229550,14870,
     & 0,0,75000,2513,75850,2541,183400,9639,279450,16939,
     & 0,0,37925,1270,75000,3717, 91700,4820,139725, 8470,
     & 0,0,60850,2038,75000,2972,157150,8394,254500,15793,
     & 0,0,47900,1605,75000,3393,116000,6099,242000,15675,
     & 0,0,75000,2513,79950,2678,193300,10159,294600,17858,
     & 0,0,39975,1339,75000,3651, 96650,5080,147300, 8929,
     & 0,0,64200,2151,75000,2864,165700,8850,268300,16647,
     & 0,0,49400,1655,75000,3345,119700,6295,249700,16175,
     & 0,0,75000,2513,82500,2764,199450,10482,304000,18428,
     & 0,0,41250,1382,75000,3609, 99725,5241,152000, 9214,
     & 0,0,66200,2218,75000,2799,171000,9135,276850,17179/

      col=int(filing(mst,1.,2.,4.,3.))
      form=int(extnd(88)).eq.1
      if(form) then
c Line 1 already excludes the artificial dividend.
         x=wdollar(taxinc,d)
c Below $75,000 the tax tables use $100 band midpoints,
c except that the first band owes zero.
         if(x.lt.75000d0) x=100*int(x/100)+50
         if(x.eq.50) x=0
         limit=x
      else
         x=max(0d0,taxinc+(cleanfagi(d,c)-c(2)))
         limit=wcent(x,d)
      endif
c "Over" excludes equality except where the tables end.
      do i=5,2,-1
         if(limit.gt.sched(1,i,col,law)) exit
         if(limit.eq.75000d0.and.sched(1,i,col,law).eq.limit) exit
      enddo
      rt=rate(i)
c From 2023 Schedule Y-1 keeps the first rate past $75,000.
      if(law.ge.2023.and.col.eq.2.and.i.eq.2) rt=rate(1)
      tax=sched(2,i,col,law)+rt*(x-sched(1,i,col,law))
      if(form) tax=anint(rndup(tax))
      end

c Form IN-111 lines 4-6 also set the IN-112 medical threshold.
      subroutine vtdeductions(d,c,law,agi,exemp,stded)
      implicit none
      integer law,col,mstsurv
      double precision d(255),c(255),agi,exemp,stded,filing
      double precision amounts(5,2018:2025)
c Columns are single/MFS, joint, HOH, age/blind and exemption.
c Each filing status is indexed separately in the IN-111 chart.
      data amounts/
     & 6000,12000, 9000,1000,4150,
     & 6150,12300, 9200,1000,4250,
     & 6250,12500, 9400,1050,4350,
     & 6350,12700, 9500,1050,4350,
     & 6500,13050, 9800,1050,4500,
     & 7000,14050,10550,1150,4850,
     & 7400,14850,11100,1200,5100,
     & 7650,15300,11450,1250,5300/

      col=int(filing(mstsurv(int(d(2))),1.,2.,3.,1.))
      stded=amounts(col,law)+amounts(4,law)*(d(9)+d(10))
      exemp=amounts(5,law)*c(68)
c 32 V.S.A. 5811(21)(C)(i) gives a surviving spouse one more, for the
c deceased spouse. So does line 5b of the 2018 form.
      if(mstsurv(int(d(2))).eq.5) exemp=exemp+amounts(5,law)
c 2019 Act 71 sec. 2. Subtract IN-111 line 6 from federal
c Schedule A line 4 only if the federal return itemizes.
c Use c(20) for the filed amount.
c There is no separate input for retirement community fees.
      if(law.ge.2019.and.c(26).gt.0d0)
     &   agi=agi-max(0d0,c(20)-exemp-stded)
      end

      subroutine vttax77(d,c,statax,law)                                  
c 2024 estimates for ntab, erate, tab23[sjh], ssbx.
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      logical in,isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      logical overcent,form21
      common/tratec/trate(1960:2026)
      double precision mill
      dimension d(255),c(255),crlw82(2,11),crlw77(2,11)
      dimension fedby(255,-1:2),shares(-1:2)
      double precision lowcr                                                    
      dimension yl(1986:2022),young(2000:2022),aif(2002:2008)                   
      dimension tab77(2,7),rate(1977:2000),ntab(1977:last),tab85(2,9)           
      dimension tab87(2,4), tab86(2,5), phone(1986:2022), tab91(2,3)            
      dimension tab95(2,4), tab01s(2,5), tab01h(2,5),tab01m(2,5)                
      dimension tab98(2,4), tab02s(2,5), tab02h(2,5),tab02m(2,5)                
     &,tab09s(2,5), tab09h(2,5),tab09m(2,5)                                     
     &,tab10s(2,5), tab10h(2,5),tab10m(2,5)                                     
     &,tab18s(2,4), tab18h(2,4),tab18m(2,4)                                     
     &,erate(1988:last),ssbx(3,2018:last)
      dimension aif10(2010:2017)                                                
      dimension tab06(2,3),aif18(2018:2020)
      dimension tab23s(3,4),tab23j(3,4),tab23h(3,4)
      dimension tab24s(3,4),tab24j(3,4),tab24h(3,4)
      dimension tab25s(3,4),tab25j(3,4),tab25h(3,4)
      integer sep                                                               
      common/data51/d51
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      data aif18/1.0d0,1.024d0,1.043d0/
c erate from "earned income tax credit" on schedult in-112
      data erate/.23d0,.25d0,4*.28d0,6*.25d0,18*.32d0,4*.36d0,3*.38d0,
     3 las*.38d0/                        
      data aif10/1.0d0,1.015d0, 1.04d0, 1.066d0, 1.085d0, 1.1015d0,             
     &  1.107d0,1.115d0/                                                        
      data aif / 1.0d0,1.016d0, 1.04d0,1.0630d0,1.09660d0,                      
     & 1.1395348830d0,1.16457960d0/
c Social Security Exemption Worksheet phaseoutstarts (m/s)/phaseoutrange                                             
c https://tax.vermont.gov/individuals/income-tax-returns/social-security-exemption
c "social security exemption worksheet"  form IN111 instructions
c This is confusing 
      data ssbx/
     8 55d3,70d3,1d4,
     9 55d3,70d3,1d4,
     & 55d3,70d3,1d4,
     1 55d3,70d3,1d4,
     2 60d3,75d3,1d4,
     3 60d3,75d3,1d4,
     4 60d3,75d3,1d4,
     5 60d3,75d3,1d4/
      data tab77 /                                                              
     &     4000.0d0, .040d0,  8000.0d0, .045d0, 12000.0d0, .05d0,               
     &    16000.0d0, .055d0, 20000.0d0, .060d0, 25000.0d0, .07d0,               
     &        1.e20, .0d0 /                                                     
      data tab85/                                                               
     &     4000.0d0, .035d0,  8000.0d0, .040d0, 12000.0d0, .045d0,              
     &    16000.0d0, .050d0, 20000.0d0, .055d0, 24000.0d0, .06d0 ,              
     &    28000.0d0, .065d0, 32000.0d0, .070d0,     1.e20, .0d0/                
      data tab86/                                                               
     &     4000.0d0, .035d0,  8000.0d0, .040d0, 12000.0d0, .045d0,              
     &    32000.0d0, .050d0,     1.e20, .0d0 /                                  
      data tab87/                                                               
     &     4000.0d0, .035d0,  8000.0d0, .040d0, 12000.0d0, .045d0,              
     &        1.e20, .050d0/                                                    
      data tab95/                                                               
     &     5000.0d0, .035d0, 10000.0d0, .040d0, 15000.0d0, .045d0,              
     &        1.e20, .050d0/                                                    
      data tab98/                                                               
     &     5000.0d0, .035d0, 10000.0d0, .040d0, 25000.0d0, .045d0,              
     &        1.e20, .050d0/                                                    
      data tab06/                                                               
     &    10000.0d0, .020d0, 25000.0d0, .045d0, 1.e20, .05d0/                   
      data tab01s/                                                              
     &    27050.0d0, 3.60d0, 65550.0d0,6.720d0,136750.0d0, 7.440d0,             
     &   297350.0d0, 8.64d0,     1.e20,9.50d0/                                  
      data tab01h/                                                              
     &    36250.0d0, 3.60d0, 93650.0d0,6.720d0,151650.0d0, 7.440d0,             
     &   297350.0d0, 8.64d0,     1.e20,9.50d0/                                  
      data tab01m/                                                              
     &    45200.0d0, 3.6d0 , 109250.0d0,6.720d0,166500.0d0, 7.440d0,            
     &   297350.0d0, 8.64d0, 1.e20, 9.50d0/                                     
      data tab02s/                                                              
     &    27950.0d0, 3.6d0, 67700.0d0, 7.20d0 ,141250.0d0, 8.50d0 ,             
     &   307050.0d0, 9.0d0,    1.e20 , 9.50d0/                                  
      data tab02m/                                                              
     &    46700.0d0, 3.6d0,112850.0d0, 7.20d0,171950.0d0, 8.50d0 ,              
     &   307050.0d0, 9.0d0,    1.e20 , 9.50d0/                                  
      data tab02h/                                                              
     &    37450.0d0, 3.6d0, 96700.0d0, 7.20d0,156600.0d0, 8.50d0 ,              
     &   307050.0d0, 9.0d0,    1.e20 , 9.50d0/                                  
      data tab09s/                                                              
     &    33950.0d0, 3.55d0, 82250.0d0,7.0d0, 171550.0d0, 8.250d0,              
     &   372950.0d0, 8.90d0,    1.e20 ,9.4d0/                                   
      data tab09m/                                                              
     &    56700.0d0, 3.55d0,137050.0d0,7.0d0, 208850.0d0, 8.250d0,              
     &   372950.0d0, 8.90d0,    1.e20 ,9.4d0/                                   
      data tab09h/ 45500.d0, 3.55d0,117450.d0,7.d0  ,190200.d0, 8.25d0,         
     &            372950.d0, 8.9d0 , 1.e20 ,9.4d0/                              
      data tab10s/ 34000.d0, 3.55d0, 82400.d0,6.8d0 ,171850.d0, 7.8d0,          
     &            373650.d0, 8.8d0 , 1.e20 ,8.95d0/                             
      data tab10m/ 56800.d0, 3.55d0,137300.d0,6.8d0 ,209250.d0, 7.8d0,          
     &            373650.d0, 8.8d0 , 1.e20 ,8.95d0/                             
      data tab10h/ 45550.d0, 3.55d0,117650.d0,6.8d0 ,190550.d0, 7.8d0,          
     &            373650.d0, 8.8d0 , 1.e20 ,8.95d0/                             
      data tab18s/ 38700.d0, 3.35d0, 93700.d0,6.6d0 ,195450.d0, 7.6d0,          
     &            1.e20 ,8.75d0/                                                
      data tab18m/ 64600.d0, 3.35d0,156150.d0,6.6d0 ,237950.d0, 7.6d0,          
     &            1.e20 ,8.75d0/                                                
      data tab18h/ 51850.d0, 3.35d0,133850.d0,6.6d0 ,216700.d0, 7.6d0,          
     &            1.e20 ,8.75d0/                                                

      data tab23s/
     s  45400d0,3.35d0,   0.00d0,  110050d00,6.60d0,1475.50d0,
     3 229550d0,7.60d0,2576.00d0,       1d20,8.75d0,5215.825d0/
      data tab23j/
     j  75850d0,3.35d0,   0.00d0,  183400d00,6.60d0,2465.125d0,
     3 279450d0,7.60d0,4299.125d0,      1d20,8.75d0,7512.80d0/
      data tab23h/
     h  60850d0,3.35d0,   0.00d0,  157150d00,6.60d0,1977.625d0,
     3 254500d0,7.60d0,3549.125d0,      1d20,8.75d0,6475.875d0/

      data tab24s/
     s  47900d0, 3.35d0,       0d0,    116000d0,6.60d0,  1556.75d0,
     4 242000d0, 7.60d0, 2716.75d0,        1d20,8.75d0, 5499.75d0/  
      data tab24j/
     j  79950d0, 3.35d0,    0.00d0,    193300d00,6.60d0, 2598.375d0,
     3 294600d0, 7.60d0,4531.375d0,         1d20,8.75d0, 7919.275d0/
      data tab24h/
     h  64200d0, 3.35d0,     0.00d0,   165700d00,6.60d0,  2086.50d0,
     3 268300d0, 7.60d0,  3743.50d0,        1d20,8.75d0,  6828.95d0/

      data tab25s/
     s  49400d0, 3.35d0,       0d0,   119700d0,6.60d0,  1605.50d0,
     4 249700d0, 7.60d0, 2802.50d0,       1d20,8.75d0,   5674.05d0/  
      data tab25j/
     j  82500d0, 3.35d0,    0.00d0,    199450d00,6.60d0,  2681.25d0,
     3 304000d0, 7.60d0, 4675.75d0,         1d20,8.75d0,  8171.75d0/
      data tab25h/
     h  66200d0, 3.35d0,     0.00d0,   171000d00,6.60d0,  2151.50d0,
     3 276850d0, 7.60d0,  3861.50d0,        1d20,8.75d0, 7045.275d0/

c The Vermont legislature reduced each of the income tax rates in               
c the 2009 session, retroactive to January 1,2009                               
c rates:    3.55%,7%,8.25%,8.9%,9.4%                                            
c brackets:  0.,33950.,82250.,171550.,372950.                                   
      data rate/                                                                
     &   2*.25d0,3*.23d0,  .24d0, 2*.26d0, 2*.265d0, .258d0, .23d0,             
     &   .25d0,4*.28d0,6*.25d0,   .24d0 /
      data ntab/ 8*7, 9, 5, 19*4,19*3,las*3/                                     
      data phone/72.d0,2*86.4d0,9*108.d0,4*126.d0,156.d0,4*162.d0,              
     &        5*156.d0,10*111.d0,las*111.d0/                                               
      data tab91/3400.d0,28.d0,13100.d0,31.d0,1.e20,34.d0/                      
      data yl/ 4*13000.0d0,14735.0d0,2*15096.0d0,16500.0d0,  17200.0d0,         
     &           17553.0d0,18130.0d0,  18568.0d0,18988.0d0,  19408.0d0,         
     &           19688.0d0,20318.0d0,  20895.0d0,21210.0d0,  21858.0d0,         
     &           22453.0d0,23100.0d0,  23958.0d0,24500.0d0,2*25498.0d0,         
     &           25743.0d0,26478.0d0,  27143.0d0,27528.0d0,2*27898.0d0,         
     &           5*28035.0d0,las*28035/                                                   
      data young/16875.0d0,17415.0d0,17910.0d0,18180.0d0,  18735.0d0,           
     &           19245.0d0,19800.0d0,20535.0d0,21000.0d0,2*21855.0d0,           
     &           22065.0d0,22695.0d0,23265.0d0,23596.0d0,2*23895.0d0,           
     &           5*24030.0d0,las*24030/                                                   
      data crlw82/ 52.0d0, 1.0d0,  68.0d0, .90d0,  84.0d0, .80d0,               
     &             99.0d0, .70d0, 115.0d0, .60d0, 130.0d0, .50d0,               
     &            145.0d0, .40d0, 162.0d0, .30d0, 178.0d0, .20d0,               
     &            195.0d0, .10d0,   1.e20, .0d0/                                
      data crlw77/ 50.0d0, 1.0d0,  65.0d0, .90d0,  80.0d0, .80d0,               
     &             95.0d0, .70d0, 110.0d0, .60d0, 125.0d0, .50d0,               
     &            140.0d0, .40d0, 155.0d0, .30d0, 170.0d0, .20d0,               
     &            185.0d0, .10d0,   1.e20, .0d0/                                
c                                                                               
      mst = int(d(2))                                                        
c Joint rates for surviving spouses, but joint-only limits stay put.
      if(law.ge.2001) mst = mstsurv(mst)
      agi = c(2)
      form21=law.eq.2021.and.int(extnd(88)).eq.1
      if(form21) then
         vtone=vtline1(d,c,ss6b)
         agi=vtone
      endif
      sep = 1                                  
      gcred=0d0                                 
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.                                                                   
      taxinc=c(29)
c IN-153 uses the smaller of Schedule D lines 15 and 16.
c Count distributions.
      vtgain=max(0d0,min(c(6),d(70)+d(18)))
c 32 V.S.A. 5811(21)(B)(ii), federal income cap in 2008-09 and
c from 2011 (2010 Act 160, secs. 60 and 62(18)), not in 2010.
      vtcap=.4d0*max(0d0,c(29))
      if(law.le.2000) then
          taxinc=vtbase(law,d,c)
c Change in that base for another cent of wages
          call wagestep(d,fedby)
          do i=-1,2
            shares(i)=vtbase(law,d,fedby(1,i))
          enddo
          fedrt=centrate(shares)
      else if(in(law,2001,2017)) then                                 
          taxinc=c(29)                                                        
          if(in(law,2002,2007)) then 
              taxinc=max(0d0,taxinc-.4d0*vtgain)
          elseif(in(law,2008,2009)) then                     
c 2009 Special Session Act 1 sec. H.47b(a) adds back the federal
c motor vehicle tax standard deduction in 2009 only.
             if(law.eq.2009.and.c(243).gt.0d0)
     &          taxinc=max(0.0d0,c(222)+c(243))
             taxinc=max(0d0,taxinc-min(.4d0*vtgain,vtcap))
          elseif(law.eq.2010) then
             taxinc=max(0d0,taxinc-min(2500d0,vtgain))
          elseif(in(law,2011,2017)) then                                                     
             taxinc=max(0d0,taxinc-min(5000d0,vtgain,vtcap))
          endif
          if(c(26).gt.0.d0.and.law.ge.2015) then                              
             addd50 = min(c(24) - c(3),d(50))                          
             taxinc = taxinc + addd50                                               
             dedadj=max(0.0d0,c(24)-(c(20)+c(23)+d(50)))-2.5*c(177)             
             addit = max(0.d0,dedadj)
             taxinc = taxinc + addit                                               
          endif       
          if(law.eq.2017) taxinc = max(0.d0,taxinc - d(22))                     
      else if(law.ge.2018) then                                                 

c Social Security Exemption Worksheet                                                      
         ssbded = 0.d0                                                             
         if(c(79).gt.0.d0) then                                              
            if(mst.eq.2) then                                                      
               phb = ssbx(2,law)                                                        
            else                                                                   
               phb = ssbx(1,law)                                                       
            endif
c The worksheet rounds the exempt share from whole-dollar AGI.
            if(int(extnd(88)).eq.1) then
               ssagi=agi
               if(.not.form21) ssagi=vtline1(d,c,ss6b)
               ssleft=phb-ssagi
               ratio=anint(twn(ssleft,0d0,1d4)/100d0)/100d0
c IN-112 subtracts the whole-dollar exemption from whole AGI.
               if(.not.form21.and.ratio.gt.0d0) agi=ssagi
               ssbded=wdollar(ratio*ss6b,d)
            else
               ssagi=cleanfagi(d,c)
               ratio=twn((phb-ssagi)/1d4,0d0,1d0)
               ssbded=ratio*c(79)
            endif
         endif                
         cgded=min(vtgain,5000d0,vtcap)
         if(form21) cgded=vtexcl(d,c,vtone)
c In 2018-20 carry whole dollars only into IN-153 for business
c returns. A loss or a zero income limit can leave no deduction.
         if(law.lt.2021.and.int(extnd(88)).eq.1.and.
     &      vtgain.gt.0d0.and.(d(17).ne.0d0.or.d(216).ne.0d0
     &      .or.any(d(211:212).ne.0d0).or.any(d(214:215).ne.0d0)
     &      .or.(extnd(86).le.0d0.and.d(213).ne.0d0))) then
            vtone=vtline1(d,c,ss6b)
            cgded=vtexcl(d,c,vtone)
         endif
         agi = agi - d(22) - cgded - ssbded

         call vtdeductions(d,c,law,agi,exemp,stded)
         taxinc = max(0.d0,agi - exemp - stded)
      endif


      if(law.le.1990.or.(law.ge.1994.and.law.le.2000)) then                     
         statax = taxinc*rate(law)                                              
         rt=rate(law)
      else if(law.ge.1991.and.law.le.1993) then
        call look(tab91,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)
      else if(law.eq.2001) then                                                 
        if(mst.eq.1) then                                                       
          call look(tab01s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)              
        else if(mst.eq.4.or.mst.eq.7) then                                      
          call look(tab01h,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)              
        else                                                                    
          taxy = taxinc*sep                                                     
          call look(tab01m,taxy,5,n,statx,1.0d00,0.0d0,rt,d)                 
          statax = statx/sep                                                    
        endif                                                                   
      else if(law.ge.2002.and.law.le.2008) then                                 
        if(mst.eq.1) then                                                       
          call look(tab02s,taxinc,5,n,statax,aif(law),0.0d0,rt,d)            
        else if(mst.eq.4.or.mst.eq.7) then                                      
          call look(tab02h,taxinc,5,n,statax,aif(law),0.0d0,rt,d)            
        else                                                                    
          taxy = taxinc*sep                                                     
          call look(tab02m,taxy,5,n,statx,aif(law),0.0d0,rt,d)               
          statax = statx/sep                                                    
        endif                                                                   
      else if(law.eq.2009) then                                                 
        if(mst.eq.1) then                                                       
          call look(tab09s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)              
        else if(mst.eq.4.or.mst.eq.7) then                                      
          call look(tab09h,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)              
        else                                                                    
          taxy = taxinc*sep                                                     
          call look(tab09m,taxy,5,n,statx,1.0d00,0.0d0,rt,d)                 
          statax = statx/sep                                                    
        endif                                                                   
      else if(law.ge.2010.and.law.le.2017) then                                 
        if(mst.eq.1) then                                                       
          call look(tab10s,taxinc,5,n,statax,aif10(law),0.0d0,rt,d)          
        else if(mst.eq.4.or.mst.eq.7) then                                      
          call look(tab10h,taxinc,5,n,statax,aif10(law),0.0d0,rt,d)          
        else                                                                    
          taxy = taxinc*sep                                                     
          call look(tab10m,taxy,5,n,statx,aif10(law),0.0d0,rt,d)             
          statax = statx/sep                                                    
        endif                                                                   
      else if(law.eq.2021.or.(in(law,2023,2025).and.
     &   int(extnd(88)).eq.1)) then
         call vtrates(d,c,law,mst,taxinc,statax,rt)
      else if(in(law,2018,2020)) then
        if(mst.eq.1) then                                                       
          call look(tab18s,taxinc,4,n,statax,aif18(law),0.0d0,rt,d)          
        else if(mst.eq.4.or.mst.eq.7) then                                      
          call look(tab18h,taxinc,4,n,statax,aif18(law),0.0d0,rt,d)          
        else                                                                    
          taxy = taxinc*sep                                                     
          call look(tab18m,taxy,4,n,statx,aif18(law),0.0d0,rt,d)             
          statax = statx/sep                                                    
        endif                                                                   
      elseif(law.eq.2023) then
        if(mst.eq.1) then 
           call tminus(tab23s(1,1),4,taxinc,statax,rt)
        elseif(mst.eq.4.or.mst.eq.7) then
           call tminus(tab23h(1,1),4,taxinc,statax,rt)
        else
            taxy=taxinc*sep
            call tminus(tab23j(1,1),4,taxy,statax,rt)
            statax=statax/sep
        endif     
      elseif(law.eq.2024) then
        if(mst.eq.1) then 
           call tminus(tab24s(1,1),4,taxinc,statax,rt)
        elseif(mst.eq.4.or.mst.eq.7) then
           call tminus(tab24h(1,1),4,taxinc,statax,rt)
        else
            taxy=taxinc*sep
            call tminus(tab24j(1,1),4,taxy,statax,rt)
            statax=statax/sep
        endif     
      elseif(law.ge.2025) then 
        if(mst.eq.1) then 
           call tminus(tab25s(1,1),4,taxinc,statax,rt)
        elseif(mst.eq.4.or.mst.eq.7) then
           call tminus(tab25h(1,1),4,taxinc,statax,rt)
        else
            taxy=taxinc*sep
            call tminus(tab25j(1,1),4,taxy,statax,rt)
            statax=statax/sep
        endif     
      endif                  
                                              
c Through 2000 rt is so far the share of federal tax. From 1988
c Vermont also pays its own percentage of the federal EIC.
      if(law.le.2000) then
         rt=rt*fedrt
         if(law.ge.1988) rt=rt-erate(law)*centrate(fedby(59,:))
         rt=twn(rt,-.99d0,9.99d0)
      endif
c 32 V.S.A. 5822(a)(6): "exceeds $150,000.00". Compare whole cents
c without the $.001 dividend. For 2015-17 and 2021, option 88
c tests the whole dollars on IN-111 line 1.
      vtagi=0d0
      if(law.ge.2015) then
         vtfagi=cleanfagi(d,c)
         vtagi=wcent(vtfagi,d)
      endif
      if(in(law,2015,2017).and.int(extnd(88)).gt.0)
     &   vtagi=wdollar(vtfagi,d)
      if(form21) vtagi=vtone
      if(vtagi.gt.150000d0) then
         vtmin=.03d0*c(2)
         if(form21) vtmin=wdollar(.03d0*vtagi,d)
         if(law.le.2017) vtmin=rndup(.03d0*vtfagi)
         amt=max(0d0,vtmin-statax)
         statax=statax+amt
      endif               
      taxbc=statax 

cNon-refundable credits                                                         
c Low Income Credit looks as repealed in 1991                                   
      lowcr = 0.                                                                
      hh=d(159)
      if(law.ge.1990.and.law.le.1994) then
         if(.not.ispuf) hh=hh-armill(d)
         if(d(68)+d(70).gt.0d0) hh=hh+gainfix(d)
      endif
      vlow=hh
      if(law.eq.1990) vlow=wcent(hh,d)
      if(law.le.1990.and.law.ge.1982.and.vlow.le.7000d0) then
        lowcr = statax * tablki(crlw82,11,statax,d)                          
      else if(((law.le.1981.and.law.ge.1978).and.d(159).le.7000.).           
     &  or.(law.eq.1977.and.d(9).gt.0.and.d(159).lt.6000.))then           
        lowcr = statax * tablki(crlw77,11,statax,d)                          
      endif                                                                     
c Students who are Vermont Residents. Maximum credit is $10.                    
c The student himself must be a taxpayer                                        
c This credit looks like repealed in 1989                                       
      studcr = 0.                                                               
      if(d(105).lt.1.0d0.and.law.le.1988)studcr = min(10.0d0,statax)         

c Refundable Credits                                                            
c Homeowner or Renter Refund claim                                              
      frac = 0.                                                                 
c 32 V.S.A. sec. 6066 bases the refund on homestead taxes paid.
      ptax = .2*d(160)+d51
      pcred = 0.                                                                
c VT Fiscal Facts pp. 74-75 and 1998 JFO study, Appendix B.
c Before 1982 assume no funds remained for younger claimants.
c Use the 1998 dependent bar (32 V.S.A. 6066(c)(2)).
      if(law.le.1994) then
        if(d(105).le.0.and.(law.ge.1982.or.d(9).gt.0)) then
          vthy=hh
          if(law.ge.1982) then
c hhincome floors the sum of split businesses, not each one.
c A loss can't offset the other spouse's profit either.
            vthy=vthy+max(0d0,d(216)-d(17))+max(0d0,-d(216))
     &           +max(0d0,-d(79))
     &           +sum(max(0d0,d(211:215)))
     &           -max(0d0,sum(d(211:215)))
          endif
          if(law.eq.1988) then
c Apply the earnings ceiling to wages first, then Schedule SE.
            wages=min(8000d0,max(0d0,d(11)))
            se=max(0d0,d(17)-d(216)+d(211)+d(212))
     &        +max(0d0,d(216)+d(214)+d(215))
            vthy=vthy-wages*trate(law)
            if(se.gt.0d0) vthy=vthy-min(se,8000d0-wages)
     &                            *c(175)/se
          else if(law.ge.1989) then
            vthy=vthy-socsec(d,c,law)
          endif
          vthy=max(0d0,vthy)
c Keep unrounded income for the refund itself.
          vthyr=vthy
          if(law.ge.1990) then
             vthyr=gainround(vthy,d)
          else if(.not.ispuf) then
             vthyr=vthy-min(.001d0,max(0d0,d(12)))
          endif
          if(law.le.1984) then
            cap=500d0
            if(law.lt.1981.and.vthy.ge.tab77(1,4)) then
              frac=tab77(2,5)
            else
              frac=tablki(tab77,ntab(law),vthy,d)
              if(.not.overcent(tab77(1,6),vthyr)) cap=0d0
            endif
          else if(law.le.1986) then
            cap=750d0
            if(law.eq.1985) then
              frac=tablki(tab85,ntab(law),vthy,d)
            else
              frac=tablki(tab86,ntab(law),vthy,d)
            endif
            if(.not.overcent(tab85(1,8),vthyr)) cap=0d0
          else
            vtband=vthy
c The rate steps from 4.5% to 5% at $12,000 also by default. Look it
c up in whole cents there.
            if(law.ge.1990.and.(int(extnd(88)).gt.0.or.
     &         vthyr.ge.12000d0)) vtband=vthyr
            frac=tablki(tab87,ntab(law),vtband,d)
            if(law.le.1990) ptax=d51+.24d0*d(160)
            cap=max(0d0,ptax)
            if(law.eq.1990) then
              cap=2000d0
              if(overcent(vthyr,60000d0)) cap=0d0
            else if(law.ge.1991) then
              cap=1350d0
              if(overcent(vthyr,45000d0)) cap=0d0
            endif
          endif
          pcred=twn(ptax-frac*vthy,0d0,cap)
          if(max(d(205),d(206)).lt.62.and.d(9).eq.0) then
            if(law.eq.1990) pcred=.90d0*pcred
            if(law.eq.1992) pcred=.96d0*pcred
            if(law.eq.1993) pcred=.79d0*pcred
          endif
c Protect half cents after the age reduction. Keep the unrounded
c refund for the federal deduction.
          if(law.ge.1990.and.pcred.gt.0d0.and.pcred.lt.cap)
     &       pcred=min(rndup(pcred),pcred+4d0*epsilon(1d0)*ptax)
        endif
      else
c Renter's Rebate Claim                                                         
          ptax = .21*d(160)                                                  
c Each rental, S corporation and other activity counts if positive.
          if(extnd(86).gt.0d0) then
             sche=max(0.0d0,c(8))
          else
             prop79=d(79)
             if(extnd(89).gt.0d0) prop79=prop79-d(211)-d(212)
             sche=max(0.0d0,d(73))+sum(max(0.0d0,d(74:78)))+
     &         max(0.0d0,prop79)+max(0.0d0,d(213))
          endif
c Business income counts by activity, less the tax on it. Interest
c and dividends over 10000 count twice only from 2010.
          vthy = d(23)+d(11)+d(12)+d(14)+d(82)+
     &    max(0.0d0,d(17)-d(216))+max(0.0d0,d(216))+
     &    sum(max(0.0d0,d(211:212)))+sum(max(0.0d0,d(214:215)))+
     &    max(0.0d0,c(6))+d(20)+d(72)+
     &    d(91)+sche+max(0.0d0,d(21))+d(22)-
     &    socsec(d,c,law)
          vthy=max(0.0d0,vthy)
          if(law.le.1997.and.d(105).le.0) then
             ptax=ptax+d51
c The exemption deduction lasted one year.
             if(law.eq.1996) vthy=max(0d0,vthy-100d0*c(68))
             frac=tablki(tab95,ntab(law),vthy,d)
             cap=max(0d0,1500d0-.5d0*max(0d0,vthy-44000d0))
             pcred=twn(ptax-frac*vthy,0d0,cap)
          else if(in(law,1998,1999)) then
             frac=tablki(tab98,ntab(law),vthy,d)
             pcred = max(ptax-frac*vthy,0.0d0)
c Leave 2000-2018 off pending year-specific renter rules.
          else if(in(law,2019,2020)) then
c Act 160 of 2020 sec. 9 applies the new renter credit starting in 2021.
c 2019-20 use 32 V.S.A. secs. 6061(5), 6062(c), 6066(b), and 6067
c (Form PR-141 / Schedule HI-144): 21% of rent less 2%/4.5%/5% of
c household income up to $47,000, capped at $3,000; dependents barred.
             mill=0d0
             if(.not.ispuf) mill=min(.001d0,max(0d0,d(12)))
             div=d(12)-mill
c 32 V.S.A. 6061(5)(A) (Act 143 of 2012 sec. 10) nets sole-proprietor
c gains and losses (HI-144 line i), but keeps rental/royalty (line l)
c and K-1/S-corp/farm gains (line m) floored separately at zero.
             d17=d(17)+d(211)+d(212)+d(214)+d(215)
             if(extnd(87).le.0d0) then
                vtfica=c(190)
             else
                vtfica=max(0.0d0,socsec(d,c,law))
             endif
             vthy=d(41)+d(23)+d(11)+div+d(14)+d(82)+
     &            max(0.0d0,d17)+max(0.0d0,c(6))+d(20)+d(72)+d(91)+
     &            sche+max(0.0d0,d(19))+max(0.0d0,d(24))+
     &            max(0.0d0,d(21))+d(22)-vtfica
             vthy=max(0.0d0,vthy)
c 32 V.S.A. 6061(5)(E): asset adjustment for interest and dividends
c over $10,000 applies only when no claimant/spouse is age 65+.
             if(d(9).eq.0d0) vthy=vthy+max(0.0d0,div+d(14)-10000.0d0)
             if(d(105).eq.0d0.and.d(160).gt.0d0) then
                if(int(extnd(88)).gt.0) then
c Schedule HI-144 and Form PR-141 print whole dollars, limit included.
                   tol=0d0
                   if(mill.gt.0d0)
     &                tol=64d0*epsilon(1d0)*max(1d0,abs(vthy))
                   vthyr=anint(vthy+tol)
                   if(vthyr.le.47000.d0) then
                      frac=tablki(tab06,3,vthyr,d)
                      pcred=twn(ptax-frac*vthy,0.0d0,3000.0d0)
                   endif
                else
c Each earner's W-2 rounds Social Security and Medicare tax to the
c cent, but socsec rounds neither. Replace them before testing the
c $47,000 limit and the $25,000 band. A half cent rounds up.
c SE tax on whole cents moves in steps of 5d-7 cents, so 1d-7
c absorbs roundoff without lifting income truly under a tie.
                   vtcent=0d0
                   do 15 k=1,2
                      vtwage=max(0d0,d(84+k))
                      if(k.eq.1.and.d(85).eq.0d0.and.d(86).eq.0d0)
     &                   vtwage=max(0d0,d(11))
                      vtss=.062d0*min(vtwage,ssmax(law))
                      vtmed=.0145d0*vtwage
                      vtcent=vtcent-vtss-vtmed+
     &                   (anint(100d0*rndup(vtss))+
     &                    anint(100d0*rndup(vtmed)))/100d0
   15              continue
                   vthyc=anint((vthy-vtcent)*100d0+1d-7)/100d0
                   if(vthyc.le.47000.d0) then
c Rounding decides only the side of $25,000, not the rate within it.
                      if(vthyc.ge.25000d0) vthyr=max(vthy,25000d0)
                      if(vthyc.lt.25000d0) vthyr=vthy
                      if(vthyc.lt.25000d0.and.vthy.ge.25000d0)
     &                   vthyr=24999.99d0
                      frac=tablki(tab06,3,vthyr,d)
                      pcred=twn(ptax-frac*vthy,0.0d0,3000.0d0)
                   endif
                endif
             endif
          else if (law.ge.2021) then 
             pcred=0d0                            
          endif                                                                 
          if(law.le.1999.and.anint(vthy).gt.47000d0) pcred = 0.

      endif
c property tax credit is applied to on income tax forms, but 
c is a credit on the property tax itself, not on the income tax
c so mrh doesn't consider it.
       if(law.eq.2021.and.mrh.eq.1) pcred=0d0
c old age telephone credit, for young people since 2000                         
c removed per suggestion mrh 2022

c earned income credit                                                          
      earncr = 0.                                                               
      if(law.ge.1988) earncr = erate(law)*c(59)                            
c Through 2000 adj already subtracts care from federal tax.
c From 2001 apply the nonrefundable credit under 32 VSA 5822(d).
c The refundable alternative under 5828c starts in 2003.
      chcr=0d0
      chcref=0d0
c Until 2022 it needs federal AGI "less than $30,000.00 (or
c $40,000.00 for married, filing jointly)". With option 88 use
c the whole-dollar federal lines on IN-111 line 1.
      carelim=30000d0
c The instructions of 2009-21 (2015 not seen) group qualifying
c widows with joint filers.
      if(mst.eq.2.or.(in(law,2009,2021).and.mst.eq.5)) carelim=40000d0
      careagi=wcent(cleanfagi(d,c),d)
      if(form21) then
         careagi=vtone
      else if(law.ge.2003.and.int(extnd(88)).eq.1) then
         careagi=vtline1(d,c,ss6b)
      endif
      if(law.ge.2003.and.careagi.lt.carelim) then
         chcref=.5d0*c(53)
      else if(law.ge.2001) then
         chcr=.24d0*c(53)
      endif

c 2018+ non-refundable crd 5% of the first $20k of char contr                   
      contr = 0.d0                                                              
      if(law.ge.2018) contr = .05*min(20000.d0,c(23))

c Child Care Cpmtribution Wprksheet IN-111
c https://tax.vermont.gov/business/child-care-contribution
      if(law.le.2023) then 
          ccsecon=0d0
      elseif(law.eq.2024) then 
          ccsecon=max(0d0,.5d0*.0011d0*d(17))
      elseif(law.ge.2025) then
          ccsecon=max(0d0,.0011d0*d(17))
      endif

c IN-111, IN-112 and IN-119 take each credit in whole dollars, and
c so the federal credit or the gift that they multiply.
      if(form21) then
         care=wdollar(c(53),d)
         if(chcr.gt.0d0) chcr=wdollar(.24d0*care,d)
         if(chcref.gt.0d0) chcref=wdollar(.5d0*care,d)
         earncr=wdollar(earncr,d)
         contr=wdollar(.05d0*min(20000d0,wdollar(c(23),d)),d)
      endif
      statax=statax+ccsecon
      credit=lowcr+studcr+chcr+contr
      statax = max(statax-credit,0.0d0)
      ctcrd=0.d0
      if(law.ge.2022) then 
        numkid=numlt(6,d)
        ctcrd=vtctc(d,c)*numkid
      endif
      refcrd=pcred+chcref+ctcrd+earncr
      statax = statax-refcrd    
      credit=credit+refcrd                
c only for Child care credit comparasing to have the amount in /calc/           
      if(chcref.gt.0) chcr = chcref                                             

      return                                                                    
      end                                                                       
      subroutine vttax22(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025)
      logical in,form
      dimension d(255),c(255)              
      dimension tab23s(3,4),tab23j(3,4),tab23h(3,4)
      dimension tab24s(3,4),tab24j(3,4),tab24h(3,4)
      dimension tab25s(3,4),tab25j(3,4),tab25h(3,4)
      double precision profits(6)
c Retirement Income Exemption Worksheet page 16 in 202 instructions
      dimension sse(4,2022:last)
      data sse/
     2 60000,75000,50000,65000,   60000,75000,50000,65000,
     4 60000,75000,50000,65000,   65000,80000,55000,70000/
      integer sep                                                               
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/vt46/ ratio,bhb,ssbded,
     & x4,x8,x9,x10,x11,x12,x15,x18,x19,x20,x21,cgded,agi,taxinc

c Social Security Exemption Worksheet phaseoutstarts (m/s)/phaseoutrange                                             
c https://tax.vermont.gov/individuals/income-tax-returns/social-security-exemption
c "social security exemption worksheet"  form IN111 instructions
c This is confusing 

      data tab23s/
     s  45400d0,3.35d0,   0.00d0,  110050d00,6.60d0,1475.50d0,
     3 229550d0,7.60d0,2576.00d0,       1d20,8.75d0,5215.825d0/
      data tab23j/
     j  75850d0,3.35d0,   0.00d0,  183400d00,6.60d0,2465.125d0,
     3 279450d0,7.60d0,4299.125d0,      1d20,8.75d0,7512.80d0/
      data tab23h/
     h  60850d0,3.35d0,   0.00d0,  157150d00,6.60d0,1977.625d0,
     3 254500d0,7.60d0,3549.125d0,      1d20,8.75d0,6475.875d0/

      data tab24s/
     s  47900d0, 3.35d0,       0d0,    116000d0,6.60d0,  1556.75d0,
     4 242000d0, 7.60d0, 2716.75d0,        1d20,8.75d0, 5499.75d0/  
      data tab24j/
     j  79950d0, 3.35d0,    0.00d0,    193300d00,6.60d0, 2598.375d0,
     3 294600d0, 7.60d0,4531.375d0,         1d20,8.75d0, 7919.275d0/
      data tab24h/
     h  64200d0, 3.35d0,     0.00d0,   165700d00,6.60d0,  2086.50d0,
     3 268300d0, 7.60d0,  3743.50d0,        1d20,8.75d0,  6828.95d0/

      data tab25s/
     s  49400d0, 3.35d0,       0d0,   119700d0,6.60d0,  1605.50d0,
     4 249700d0, 7.60d0, 2802.50d0,       1d20,8.75d0,   5674.05d0/  
      data tab25j/
     j  82500d0, 3.35d0,    0.00d0,    199450d00,6.60d0,  2681.25d0,
     3 304000d0, 7.60d0, 4675.75d0,         1d20,8.75d0,  8171.75d0/
      data tab25h/
     h  66200d0, 3.35d0,     0.00d0,   171000d00,6.60d0,  2151.50d0,
     3 276850d0, 7.60d0,  3861.50d0,        1d20,8.75d0, 7045.275d0/

      mst = int(d(2))                                                        
      mst = mstsurv(mst)
      agi = c(2)
      form=int(extnd(88)).eq.1
      if(form) then
         vtone=vtline1(d,c,ss6b)
         agi=vtone
      endif
      sep = 1                                  
      gcred=0d0                                 
      chcref=0
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt = 0.
c Capital Gains Exclusion (Form IN-153 2025 line numbers) 
c Schedule D includes distributions but excludes dividends.
      x2=min(c(6),d(70)+d(18))
      x4=x2
      x8=max(0d0,x4)
      x9=min(x8,5000d0)
c Lines 20-21 use federal taxable income after deductions.
      ftaxinc=max(0d0,c(29))
      cgded=min(x9,.4d0*ftaxinc)
      if(form) cgded=vtexcl(d,c,vtone)
      dedf=0d0

c Social Security Exemption Worksheet                                                      
      ssbded = 0.d0                                                             
      if(c(79).gt.0.d0) then                                              
         if(mst.eq.2) then                                                      
            phb = sse(2,law)                                                       
         else                                                                   
            phb = sse(1,law)                                                       
         endif
c The worksheet rounds the exempt share from whole-dollar AGI.
         if(int(extnd(88)).eq.1) then
            ssagi=agi
            if(.not.form) ssagi=vtline1(d,c,ss6b)
            ssleft=phb-ssagi
            ratio=anint(twn(ssleft,0d0,1d4)/100d0)/100d0
c IN-112 subtracts the whole-dollar exemption from whole AGI.
            if(.not.form.and.ratio.gt.0d0) agi=ssagi
            ssbded=wdollar(ratio*ss6b,d)
         else
            ssagi=cleanfagi(d,c)
            ratio=twn((phb-ssagi)/1d4,0d0,1d0)
            ssbded=ratio*c(79)
         endif
      endif                                                                    
      agi = agi - d(22) - cgded - ssbded
      call vtdeductions(d,c,law,agi,exemp,stded)
      taxinc = max(0.d0,agi - exemp - stded)
      if(law.eq.2022.or.(in(law,2023,2025).and.
     &   int(extnd(88)).eq.1)) then
         call vtrates(d,c,law,mst,taxinc,statax,rt)
      elseif(law.eq.2023) then
        if(mst.eq.1) then 
           call tminus(tab23s(1,1),4,taxinc,statax,rt)
        elseif(mst.eq.4.or.mst.eq.7) then
           call tminus(tab23h(1,1),4,taxinc,statax,rt)
        else
            taxy=taxinc*sep
            call tminus(tab23j(1,1),4,taxy,statax,rt)
            statax=statax/sep
        endif     
      elseif(law.eq.2024) then
        if(mst.eq.1) then 
           call tminus(tab24s(1,1),4,taxinc,statax,rt)
        elseif(mst.eq.4.or.mst.eq.7) then
           call tminus(tab24h(1,1),4,taxinc,statax,rt)
        else
           taxy=taxinc*sep
           call tminus(tab24j(1,1),4,taxy,statax,rt)
           statax=statax/sep
        endif     
      elseif(law.ge.2025) then 
        if(mst.eq.1) then 
           call tminus(tab25s(1,1),4,taxinc,statax,rt)
        elseif(mst.eq.4.or.mst.eq.7) then
           call tminus(tab25h(1,1),4,taxinc,statax,rt)
        else
            taxy=taxinc*sep
            call tminus(tab25j(1,1),4,taxy,statax,rt)
            statax=statax/sep
        endif     
      endif                  
                                              
c If c2>$150k, enter the amount that is higher:    
c 1) 3% of c(2) or                        
c 2) tax calculated on Vermont Taxable Income applicable rate sch       
c 32 V.S.A. 5822(a)(6): "exceeds $150,000.00". Compare whole cents
c without the $.001 dividend. IN-111 line 8 tests line 1 in
c whole dollars under option 88.
      vtfagi=cleanfagi(d,c)
      vtagi=wcent(vtfagi,d)
      if(form) vtagi=vtone
      if(vtagi.gt.150000d0) then
         vtmin=.03d0*c(2)
         if(form) vtmin=wdollar(.03d0*vtagi,d)
         amt=max(0d0,vtmin-statax)
         statax=statax+amt
      endif               
      taxbc=statax 

c Refundable Credits                                                            
c Homeowner or Renter Refund claim                                              
      frac = 0.                                                                 
      ptax = .2*d(160)+d(51)                                              
      pcred = 0.                                                                
c Renter's Rebate Claim                                                         
      ptax = .21*d(160)                                                  
      vthy = d(23)+d(11)+d(12)+d(14)+d(82)+                  
     &    max(0.0d0,d(17))+max(0.0d0,c(6))+d(20)+d(72)+           
     &    d(91)+max(0.0d0,c(8))+max(0.0d0,d(21))+d(22)-           
     &    socsec(d,c,law)+max(0.0d0,d(12)+d(14)-10000)

c Child and dependent care credit                                                
      base = c(53)                                                         
      if(law.ge.2022) then 
         chcref=.72*base
      else
         chcref=.24*base                                                          
      endif

c 2018+ non-refundable crd 5% of the first $20k of char contr                   
      contr = .05*min(20000.d0,c(23))

c earned income credit
      if(law.ge.2025.and.d(225).eq.0) then
         earncr=c(59)
      else
         earncr=.38*c(59)
      endif
      chcr = 0.                                                                 
                                                              

c Child Care Cpmtribution Wprksheet IN-111
c https://tax.vermont.gov/business/child-care-contribution
c Worksheet line 1 is Schedule SE line 6 (c219+c220); 2024 line 4
c excludes half for income earned before July 1, 2024.
c The base is each person's self-employment income under 26 USC 1402
c (32 VSA 10552(5)), which excludes net earnings under $400.
      secc1=c(219)
      secc2=c(220)
c Schedule SE lines 3 and 4a: round each business, then each
c spouse's net earnings before the line 4c test.
      if(form.and.law.ge.2024) then
         call cprofits(d,profits)
         profits=anint(profits)
         secc1=wdollar(.9235d0*sum(profits(1:3)),d)
         secc2=wdollar(.9235d0*sum(profits(4:6)),d)
      endif
      if(wcent(secc1,d).lt.400d0) secc1=0d0
      if(wcent(secc2,d).lt.400d0) secc2=0d0
      if(law.le.2023) then 
          ccsecon=0d0
      elseif(law.eq.2024) then 
          ccsecon=max(0d0,.5d0*.0011d0*(secc1+secc2))
      elseif(law.ge.2025) then
          ccsecon=max(0d0,.0011d0*(secc1+secc2))
      endif

c Round each IN-111 and IN-112 entry before combining them.
      if(form) then
         chcref=wdollar(.72d0*wdollar(c(53),d),d)
         earncr=wdollar(earncr,d)
         contr=wdollar(.05d0*min(20000d0,wdollar(c(23),d)),d)
         ccsecon=wdollar(ccsecon,d)
      endif
      credit=contr
c IN-111 line 20 = line 16 - credits, not below 0; line 21 (child
c care contribution) is added after, so credits do not offset it.
      statax = max(statax-credit,0.0d0)
      statax=statax+ccsecon
      ctc=0.d0
      if(law.le.2024) then
         numkid=numlt(6,d)
      else
         numkid=numlt(7,d)
      endif
      ctc=vtctc(d,c)*numkid
      refcrd=pcred+chcref+ctc+earncr
      statax = statax-refcrd    
      credit=credit+refcrd                
c only for Child care credit comparasing to have the amount in /calc/           
      if(chcref.gt.0) chcr = chcref 
      if(int(extnd(30)).eq.146) write(*,vt46)
      return                                                                    
      end                                                                       

c 32 V.S.A. 5830f(b): each child's $1,000 falls by $20 for each $1,000
c "or fraction thereof" of AGI over $125,000. The IN-112 table uses
c federal AGI (IN-111 line 1), before Vermont's subtractions, in whole
c dollars. Option 88 follows the table. The default interpolates.
      double precision function vtctc(d,c)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c 32 V.S.A. 5830f(a) requires federal eligibility except for ID.
      if(d(105).gt.0d0) then
         vtctc=0d0
         return
      endif
      steps=max(0d0,c(2)-125000d0)/1000d0
c The credit is gone after 50 steps.
      if(int(extnd(88)).eq.1) steps=dble(ceiling(min(50d0,
     &   max(0d0,vtline1(d,c,ss6b)-125000d0)/1000d0)))
      vtctc=max(0d0,1000d0-20d0*steps)
      end

      double precision function vtbase(law,d,c)
c Federal tax that Vermont took a share of through 2000. IN-111
c starts with federal tax after surtaxes and gain rates.
c AMT is separate from tax before credits even in 2000.
      implicit none
      integer law
      double precision d(255),c(255)
      vtbase=c(28)
      if(law.ge.1988) vtbase=c(52)
      vtbase=vtbase+c(70)+d(39)+d(42)-(c(53)+c(54)+d(33))
      vtbase=max(0d0,vtbase)
      end

c Schedule IN-153 in whole dollars: the smaller of Schedule D lines
c 15 and 16, up to $5,000 and 40% of federal taxable income.
c fed is federal AGI from whole-dollar lines. Form 1040 has the
c business income deduction on a line of its own.
      double precision function vtexcl(d,c,fed)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),w(6),v(255)
      common /psubr/ dummy(13),extnd(0:100)
      gain=max(0d0,min(wgains(d,c),wdollar(d(70)+d(18),d)))
      vtexcl=0d0
      if(gain.eq.0d0) return
c c(222) is taxable income before QBI and the senior deduction.
      before=fed-wdollar(c(2)-c(222),d)-wdollar(c(221),d)
      if(before.le.0d0) return
c At $15,625 even a full 20% deduction leaves $12,500, enough
c for the $5,000 cap. This covers every Form 8995-A phaseout.
      taxed=before
      if(before.lt.15625d0) then
c Form 8995 lines 1-5. Use each Schedule C and S corporation
c separately and subtract the Schedule SE deductions used by AGI.
         iyr=int(d(101))
         call cprofits(d,w)
         se=.5d0*c(175)
         if(iyr.ge.2024.or.extnd(87).le.0d0) then
            se=.5d0*c(213)
     &           +seline(iyr,c(209),d(85),w(1),w(2),w(3))
     &           +seline(iyr,c(210),d(86),w(4),w(5),w(6))
         endif
c Only allowed business losses count. Give Form 461 the same
c whole-dollar profits and Schedule E total as fedlines.
         v=d
         w=[(wdollar(w(k),d),k=1,6)]
         v(17)=w(1)+w(4)
         v(216)=w(4)
         v(211:212)=w(2:3)
         v(214:215)=w(5:6)
         v(213)=wdollar(d(213),d)
         schede=wdollar(sum(d(73:79)),d)+v(213)
         if(extnd(86).gt.0d0) schede=wdollar(d(142),d)
         call form461(v,iyr,schede,extnd(86).gt.0d0,profit,
     &        disallowed,eblnii,business,service,share)
         qbi=max(0d0,wdollar(business+service,d)-wdollar(se,d))
c Lines 11-15. Net capital gain includes qualified dividends.
         divs=wdollar(d(12)-agimill(iyr),d)
         room=max(0d0,before-gain-divs)
         taxed=max(0d0,before-wdollar(.2d0*min(qbi,room),d))
      endif
      vtexcl=min(gain,5000d0,wdollar(.4d0*taxed,d))
      end

c Form IN-111 line 1 in whole dollars. Form 1040 rounds each line
c before it adds them, so several incomes can round apart.
      double precision function vtline1(d,c,ss)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      fagi=cleanfagi(d,c)
      ss=c(79)
      vtline1=fagiround(d,c,fagi,ss)
      vtline1=fedlines(d,c,fagi,ss,agimill(int(d(101))))
      end
