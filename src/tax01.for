      subroutine tax01 (lawyr,taxinc,sepret,nfile,rate,tax,data,brac15,         
     &                  regtax,taxng,taxltg,ltg,sch10,sch20,sch25,              
     &                  addtax,cglong)
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2026)
      double precision ltg                                                      
      dimension data(255)                                                       
      namelist/nml/xl4,xl5,xl6,xl7,xl8,xl9,xl10,xl11,xl12,xl13
     &xl14,xl15,xl16,xl17,xl18,xl19,xl20,xl21,sch5,xl23,xl29,
     & XL31,XL32,XL34,XL35,SCH15,XL37,SCH20,XL39,XL40,XL41,XL42,
     & xl43,sch25,xl46,sch28,taxltg,addtax,topbrk,taxin9,taxinc
      common /tab01/ top01(21),tmr01(21),ibeg01(3)                              
      common /tab02/ top02(21),tmr02(21),ibeg02(3)                              
      common /tab03/ top03(21),tmr03(21),ibeg03(3)                              
      common /tab04/ top04(21),tmr04(21),ibeg04(3)                              
      common /tab05/ top05(21),tmr05(21),ibeg05(3)                              
      common /tab06/ top06(21),tmr06(21),ibeg06(3)                              
      common /tab07/ top07(21),tmr07(21),ibeg07(3)                              
      common /tab08/ top08(21),tmr08(21),ibeg08(3)                              
      common /tab09/ top09(21),tmr09(21),ibeg09(3)                              
      common /tab10/ top10(21),tmr10(21),ibeg10(3)                              
      common /tab11/ top11(21),tmr11(21),ibeg11(3)                              
      common /tab12/ top12(21),tmr12(21),ibeg12(3)                              
      common /tab13/ top13(24),tmr13(24),ibeg13(3)                              
      common /tab14/ top14(24),tmr14(24),ibeg14(3)                              
      common /tab15/ top15(24),tmr15(24),ibeg15(3)                              
      common /tab16/ top16(24),tmr16(24),ibeg16(3)                              
      common /tab17/ top17(24),tmr17(24),ibeg17(3)                              
      common /tab18/ top18(24),tmr18(24),ibeg18(3)                              
      common /tab19/ top19(24),tmr19(24),ibeg19(3)                              
      common /tab20/ top20(24),tmr20(24),ibeg20(3)                              
      common /tab21/ top21(24),tmr21(24),ibeg21(3)                              
      common /tab22/ top22(24),tmr22(24),ibeg22(3) 
      common /tab23/ top23(24),tmr23(24),ibeg23(3)   
      common /tab24/ top24(24),tmr24(24),ibeg24(3)   
      common /tab25/ top25(24),tmr25(24),ibeg25(3)   
      common /tab26/ top26(24),tmr26(24),ibeg26(3)   
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /newshr/comnew(255)                                                
      common /cgrt/ cgrat1,cgrate                                               
      dimension ibeg(3),toptab(24),tmrtab(24)              
      integer sepret                                                            
      at28 = 0.                                                                 
      x2012 = 1.973                                                             
      x2013 = 2.0223                                                            
      nmax = 21                                                                 
      if(lawyr.ge.2013) nmax = 24                                               
      if(lawyr.eq.2001) then                                                    
         do 11 i=1,3                                                            
         ibeg(i) = ibeg01(i)                                                    
11       continue                                                               
         do 12 i=1,21                                                           
         toptab(i) = top01(i)                                                   
         tmrtab(i) = tmr01(i)                                                   
12       continue                                                               
      else if(lawyr.eq.2002) then                                               
         do 21 i=1,3                                                            
         ibeg(i) = ibeg02(i)                                                    
21       continue                                                               
         do 22 i=1,21                                                           
         toptab(i) = top02(i)                                                   
         tmrtab(i) = tmr02(i)                                                   
22       continue                                                               
      else if(lawyr.eq.2003) then                                               
         do 31 i=1,3                                                            
         ibeg(i) = ibeg03(i)                                                    
31       continue                                                               
         do 32 i=1,21                                                           
         toptab(i) = top03(i)                                                   
         tmrtab(i) = tmr03(i)                                                   
32       continue                                                               
      elseif(lawyr.eq.2004) then                                                
         do 41 i=1,3                                                            
         ibeg(i) = ibeg04(i)                                                    
41       continue                                                               
         do 42 i=1,21                                                           
         toptab(i) = top04(i)                                                   
         tmrtab(i) = tmr04(i)                                                   
42       continue                                                               
      elseif(lawyr.eq.2005) then                                                
         do 51 i=1,3                                                            
         ibeg(i) = ibeg05(i)                                                    
51       continue                                                               
         do 52 i=1,21                                                           
         toptab(i) = top05(i)                                                   
         tmrtab(i) = tmr05(i)                                                   
52       continue                                                               
      elseif(lawyr.eq.2006) then                                                
         do 61 i=1,3                                                            
         ibeg(i) = ibeg06(i)                                                    
61       continue                                                               
         do 62 i=1,21                                                           
         toptab(i) = top06(i)                                                   
         tmrtab(i) = tmr06(i)                                                   
62       continue                                                               
      elseif(lawyr.eq.2007) then                                                
         do 71 i=1,3                                                            
         ibeg(i) = ibeg07(i)                                                    
71       continue                                                               
         do 72 i=1,21                                                           
         toptab(i) = top07(i)                                                   
         tmrtab(i) = tmr07(i)                                                   
72       continue                                                               
      elseif(lawyr.eq.2008) then                                                
         do 81 i=1,3                                                            
         ibeg(i) = ibeg08(i)                                                    
81       continue                                                               
         do 82 i=1,21                                                           
         toptab(i) = top08(i)                                                   
         tmrtab(i) = tmr08(i)                                                   
82       continue                                                               
      elseif(lawyr.eq.2009) then                                                
         do 83 i=1,3                                                            
         ibeg(i) = ibeg09(i)                                                    
83       continue                                                               
         do 84 i=1,21                                                           
         toptab(i) = top09(i)                                                   
         tmrtab(i) = tmr09(i)                                                   
84       continue                                                               
      elseif(lawyr.eq.2010) then                                                
         do 85 i=1,3                                                            
         ibeg(i) = ibeg10(i)                                                    
85       continue                                                               
         do 86 i=1,21                                                           
         toptab(i) = top10(i)                                                   
         tmrtab(i) = tmr10(i)                                                   
86       continue                                                               
      elseif(lawyr.eq.2011) then                                                
          do 91 i=1,3                                                           
          ibeg(i) = ibeg11(i)                                                   
91        continue                                                              
          do 92 i=1,21                                                          
          toptab(i) = top11(i)                                                  
          tmrtab(i) = tmr11(i)                                                  
92        continue                                                              
      elseif(lawyr.eq.2012) then                                                
          do 95 i=1,3                                                           
          ibeg(i) = ibeg12(i)                                                   
95        continue                                                              
          do 96 i=1,21                                                          
          toptab(i) = top12(i)                                                  
          tmrtab(i) = tmr12(i)                                                  
96        continue                                                              
      elseif(lawyr.eq.2013) then                                                
          do 901 i=1,3                                                          
          ibeg(i) = ibeg13(i)                                                   
901       continue                                                              
          do 902 i=1,24                                                         
          toptab(i) = top13(i)                                                  
          tmrtab(i) = tmr13(i)                                                  
902       continue                                                              
      elseif(lawyr.eq.2014) then                                                
c Federal Individual Income Tax Rates for 2014                                  
          do 911 i=1,3                                                          
          ibeg(i) = ibeg14(i)                                                   
911       continue                                                              
          do 912 i=1,24                                                         
          toptab(i) = top14(i)                                                  
          tmrtab(i) = tmr14(i)                                                  
912       continue                                                              
      elseif(lawyr.eq.2015) then                                                
c Federal Individual Income Tax Rates for 2015                                  
          do 921 i=1,3                                                          
          ibeg(i) = ibeg15(i)                                                   
921       continue                                                              
          do 922 i=1,24                                                         
          toptab(i) = top15(i)                                                  
          tmrtab(i) = tmr15(i)                                                  
922       continue                                                              
      elseif(lawyr.eq.2016) then                                                
          do 931 i=1,3                                                          
          ibeg(i) = ibeg16(i)                                                   
931       continue                                                              
          do 932 i=1,24                                                         
          toptab(i) = top16(i)                                                  
          tmrtab(i) = tmr16(i)                                                  
932       continue                                                              
      elseif(lawyr.eq.2017) then                                                
c Federal Individual Income Tax Rates for 2017                                  
          do 941 i=1,3                                                          
          ibeg(i) = ibeg17(i)                                                   
941       continue                                                              
          do 942 i=1,24                                                         
          toptab(i) = top17(i)                                                  
          tmrtab(i) = tmr17(i)                                                  
942       continue                                                              
      elseif(lawyr.eq.2018) then                                                
c Federal Individual Income Tax Rates for 2018                                  
          do 951 i=1,3                                                          
          ibeg(i) = ibeg18(i)                                                   
951       continue                                                              
          do 952 i=1,24                                                         
          toptab(i) = top18(i)                                                  
          tmrtab(i) = tmr18(i)                                                  
952       continue                                                              
      elseif(lawyr.eq.2019) then                                                
c Federal Individual Income Tax Rates for 2019                                  
          do 961 i=1,3                                                          
          ibeg(i) = ibeg19(i)                                                   
961       continue                                                              
          do 962 i=1,24                                                         
          toptab(i) = top19(i)                                                  
          tmrtab(i) = tmr19(i)                                                  
962       continue                                                              
      elseif(lawyr.eq.2020) then                                                
c Federal Individual Income Tax Rates for 2020                                  
          do 971 i=1,3                                                          
          ibeg(i) = ibeg20(i)                                                   
971       continue                                                              
          do 972 i=1,24                                                         
          toptab(i) = top20(i)                                                  
          tmrtab(i) = tmr20(i)                                                  
972       continue                                                              
      elseif(lawyr.eq.2021) then                                                
c Federal Individual Income Tax Rates for 2021                                  
          do 981 i=1,3                                                          
          ibeg(i) = ibeg21(i)                                                   
981       continue                                                              
          do 982 i=1,24                                                         
          toptab(i) = top21(i)                                                  
          tmrtab(i) = tmr21(i)                                                  
982       continue                                                              
      elseif(lawyr.eq.2022) then                                                
c Federal Individual Income Tax Rates for 2022                                 
          do 991 i=1,3                                                          
          ibeg(i) = ibeg22(i)                                                   
991       continue                                                              
          do 992 i=1,24                                                         
          toptab(i) = top22(i)                         
          tmrtab(i) = tmr22(i)                               
992       continue                                                              
       elseif(lawyr.eq.2023) then 
c Federal Individual INcome Tax Rates for 2023
          do 995 i=1,3                                                          
          ibeg(i) = ibeg23(i)                                                   
995       continue                                                              
          do 996 i=1,24                                                         
          toptab(i) = top23(i)                         
          tmrtab(i) = tmr23(i)                               
996       continue
       elseif(lawyr.eq.2024) then 
c Federal Individual INcome Tax Rates for 2024
          do i=1,3                                                          
             ibeg(i) = ibeg24(i)                                                   
          enddo                                                              
          do i=1,24                                                         
             toptab(i) = top24(i)                         
             tmrtab(i) = tmr24(i)                               
          enddo
       elseif(lawyr.eq.2025) then 
c Federal Individual INcome Tax Rates for 2025
          do i=1,3                                                          
             ibeg(i) = ibeg25(i)                                                   
          enddo                                                             
          do i=1,24                                                         
          toptab(i) = top25(i)                         
          tmrtab(i) = tmr25(i)                               
          enddo
       elseif(lawyr.eq.2026) then 
c Federal Individual INcome Tax Rates for 2026
          do i=1,3                                                          
             ibeg(i) = ibeg26(i)                                                   
          enddo                                                              
          do i=1,24                                                         
             toptab(i) = top26(i)                         
             tmrtab(i) = tmr26(i)                               
          enddo
      elseif(lawyr.ge.2027) then                                                
c Federal Individual Income Tax Rates for 2027+                                 
          do 993 i=1,3                                                          
          ibeg(i) = ibeg26(i)                                                   
993       continue                                                              
          do 994 i=1,24                                                         
          toptab(i) = top26(i)*xndxa(lawyr)/xndxa(2026)                         
          tmrtab(i) = tmr26(i)*(1+extnd(76)/100)                                
994       continue                                                              
          do 1001 j = 0,2                                                       
          tmrtab(6+8*j) = tmrtab(6+8*j) + extnd(63)                             
          tmrtab(7+8*j) = tmrtab(7+8*j) + extnd(64)                             
          tmrtab(8+8*j) = tmrtab(8+8*j) + extnd(65)                             
1001      continue                                                              
c extnd(45) - the top rate is extnd(45)                                         
          if(extnd(45).gt.0) then                                               
           do 934 j= 1,nmax                                                     
           tmrtab(j) = min(extnd(45),tmrtab(j))                                 
934        continue                                                             
          endif                                                                 

      endif                                                                     
      if(extnd(46).gt.0) then                                                   
        if(lawyr.ge.2013) then                                                  
c extnd(46) adds a little to the 3 top bracket rates 2013+                      
           do 905 j= 0,2                                                        
             tmrtab(6+8*j) = tmrtab(6+8*j) + extnd(46)                          
             tmrtab(7+8*j) = tmrtab(7+8*j) + extnd(46)                          
             tmrtab(8+8*j) = tmrtab(8+8*j) + extnd(46)                          
905        continue                                                             
        else                                                                    
c extnd(46) adds a little to the 2 top bracket rates 2001-2012                  
           do 906 j= 0,2                                                        
             tmrtab(6+7*j) = tmrtab(6+7*j) + extnd(46)                          
             tmrtab(7+7*j) = tmrtab(7+7*j) + extnd(46)                          
906        continue                                                             
        endif                                                                   
      endif                                                                     
c 15% rate bracket for joint returns as percentage of 15% for singles           
c added 10/01/2007                                                              
      last1 = ibeg(1) + ibeg(3) - ibeg(2) - 1                                   
      last2 = last1 - 1                                                         
      tmrtab(last1) = tmrtab(last1) + extnd(18)                                 
      tmrtab(last2) = tmrtab(last2) + extnd(19)                                 
      tmrtab(ibeg(1)-1)  = tmrtab(ibeg(1)-1) + extnd(18)                        
      tmrtab(ibeg(1)-2)  = tmrtab(ibeg(1)-2) + extnd(19)                        
      tmrtab(ibeg(3)-1)  = tmrtab(ibeg(3)-1) + extnd(18)                        
      tmrtab(ibeg(3)-2)  = tmrtab(ibeg(3)-2) + extnd(19)                        
c extnd(59) - Marty wants to simulate the effect of a 20% reduction in the brack
c rates(No change in capital gains or AMT)                                      
       do 359 i = 1,nmax                                                        
          tmrtab(i) = (1-extnd(59))*tmrtab(i)                                   
359    continue                                                                 
c extnd(60) - Marty wants to subtract a fixed number of                         
c percentage points from the tax rate                                           
      do 360 i = 1,nmax                                                         
          tmrtab(i) = max(0.0d0,tmrtab(i) - extnd(60))                          
360   continue                                                                  
      if(extnd(48).gt.0.and.lawyr.eq.2005) then                                 
c extnd48 changes the top rate a little for the year 2005                       
          do 999 j= 0,2 
              tmrtab(7+7*j) = tmrtab(7+7*j) + extnd(48)                             
999       continue                                                              
      endif                                                                     

      cglong = max(0.0d0,ltg-data(115))                                         
      taxin9 = max(0.0d0,taxinc-cglong)                                         
c !!! it is important to have cglong formula for 2013+ and high taxinc !!!      
      taxltg = 0.                                                               
      sch10 = 0                                                                 
      sch20 = 0                                                                 
      sch25 = 0                                                                 
      sch28 = 0                                                                 
      r10 = 0.                                                                  
      r20 = 0.                                                                  
c Regular Tax calculation                                                       
      acc = 0.     
      itab = ibeg(nfile)                                                        
      itab0 = itab+1                                                            
      faster = taxinc*sepret                                                    
101   itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 100                                      
      rate = tmrtab(itab)*ratmul                                                
      acc = acc+rate*(toptab(itab)-toptab(itab-1)) 
      goto 101                                                                  
100   continue                                                                  
      regrat = tmrtab(itab)*ratmul                                              
      regtax = (acc+regrat*(faster-toptab(itab-1)))/sepret
      if(taxinc.eq.0.0d0) regrat=tmrtab(itab0)*ratmul                         
      if(regtax.le.0.0d0) regtax=0.                                           
      comnew(153) = regrat*100                                                  
      tax = regtax     
      bp = toptab(itab-1)                                                       
c brac15 definition                                                             
      if(nfile.eq.1) then                                                       
          brac15 = toptab(17)                                                   
          if(lawyr.ge.2013.and.lawyr.le.2017) brac15 = toptab(19)               
          if(lawyr.eq.2018) brac15 = 38600.d0                                   
          if(lawyr.eq.2019) brac15 = 39375.d0                                   
          if(lawyr.eq.2020) brac15 = 40000.d0                                   
          if(lawyr.eq.2021) brac15 = 40400.d0                                   
          if(lawyr.eq.2022) brac15 = 41675.d0   
c Maximum zero rate amounts, Rev. Proc. 2022-38, 2023-34, 2024-40, 2025-32
          if(lawyr.eq.2023) brac15 = 44625.d0
          if(lawyr.eq.2024) brac15 = 47025.d0
          if(lawyr.eq.2025) brac15 = 48350.d0
          if(lawyr.ge.2026) brac15 = 49450*xndx/xndxa(2026)
      else if(nfile.eq.3) then                                                  
          brac15 = toptab(10)                                                   
          if(lawyr.ge.2013.and.lawyr.le.2017) brac15 = toptab(11)               
          if(lawyr.eq.2018) brac15 = 51700.d0                                   
          if(lawyr.eq.2019) brac15 = 52750.d0                                   
          if(lawyr.eq.2020) brac15 = 53600.d0                                   
          if(lawyr.eq.2021) brac15 = 54100.d0                                   
          if(lawyr.eq.2022) brac15 = 55800.d0 
          if(lawyr.eq.2023) brac15 = 59750.d0
          if(lawyr.eq.2024) brac15 = 63000.d0
          if(lawyr.eq.2025) brac15 = 64750.d0
          if(lawyr.ge.2026) brac15 = 66200*xndx/xndxa(2026)
      else                                                                      
          if(lawyr.le.2017) brac15 = toptab(3)/sepret                           
          if(lawyr.eq.2018) brac15 = 77200.d0/sepret                            
          if(lawyr.eq.2019) brac15 = 78750.d0/sepret                            
          if(lawyr.eq.2020) brac15 = 80000.d0/sepret                            
          if(lawyr.eq.2021) brac15 = 80800.d0/sepret                            
          if(lawyr.eq.2022) brac15 = 83350.d0/sepret
c the separate-return amounts are half the joint amounts in 2023-2026
          if(lawyr.eq.2023) brac15 = 89250.d0/sepret
          if(lawyr.eq.2024) brac15 = 94050.d0/sepret
          if(lawyr.eq.2025) brac15 = 96700.d0/sepret
          if(lawyr.ge.2026) brac15 = (98900.d0/sepret)*xndx/xndxa(2026)
      endif                                                                     
c Capital Gain rates definition                                                 
      cgrat1 = .1*cgmul                                                         
      cgrate = .2*cgmul                                                         
c Tax Increase Prevention and reconciliation Act of 2005                        
      if(lawyr.ge.2003) then                                                    
           cgrat1 = .05*cgmul                                                   
           if(lawyr.ge.2008) cgrat1 = 0.                                        
           cgrate = .15*cgmul                                                   
      endif                                                                     
c 2001 and 2002 tax special tax calculation                                     
      if(lawyr.le.2002) then                                                    
         xl4 = max(0.0d0,ltg - data(138))                                       
         xl5 = max(0.0d0,data(68)+data(117))                                    
         xl6 = max(0.0d0,min(xl5,data(117)))                                    
         xl9 = max(0.0d0,xl4-xl6-data(115))                                     
         xl10 = max(0.0d0,taxinc - xl9)                                         
         xl12 = min(xl10,brac15)                                                
         xl13 = max(0.0d0,taxinc - xl4)                                         
         taxin9 = max(xl12,xl13)                                                
c taxng calculation                                                             
         acc = 0.                                                               
         itab = ibeg(nfile)                                                     
         faster = taxin9*sepret                                                 
10       itab = itab+1                                                          
         if (faster.le.toptab(itab)) goto 200                                   
         rate = tmrtab(itab)*ratmul                                             
         if(rate.ge..27.and.rate.le..29)                                        
     &   at28 = (faster-toptab(itab-1))/sepret                                  
         acc = acc+rate*(toptab(itab)-toptab(itab-1))                           
         goto 10                                                                
200      continue                                                               
         rate = tmrtab(itab)*ratmul                                             
         taxng = (acc+rate*(faster-toptab(itab-1)))/sepret                      
         bpng = toptab(itab-1)                                                  
         if(taxin9.le.0) rate = 0.                                              
c If gains exactly fill line 39, the next dollar of wages
c faces the ordinary rate before the 2001 line 47 credit.
         if(lawyr.eq.2001.and.taxinc.eq.ltg.and.
     &      taxinc.lt.brac15) rate=regrat
         if(taxng.le.0) taxng = 0.                                              
c 2001-02 Schedule D lines 26-28. The lower bracket ends at
c taxable income even when the net gain exceeds that income.
         xl16 = max(0d0,min(brac15,taxinc)-xl12)
         sch10 = cgrat1*xl16                                                    
         xl22 = min(taxinc,xl9)                                                 
         xl24 = max(0.0d0,xl22 - xl16)                                          
         sch20 = cgrate*xl24                                                    
         xl26 = min(xl4,data(115))                                              
         xl27 = xl4+taxin9                                                      
         xl29 = max(0.0d0,xl27-taxinc)                                          
         xl30 = max(0.0d0,xl26-xl29)                                            
         sch25 = .25*xl30                                                       
         xl33 = taxinc-(taxin9+xl16+xl24+xl30)                                  
         sch28 = .28*max(0.0d0,xl33)                                            
         taxltg=sch10+sch20+sch25+sch28                                         
      endif                                                                     
      if(lawyr.eq.2003) then                                                    
c line-by-line 2003 sch D calculations                                          
         xl1 = taxinc                                                           
         xl6 = data(176)                                                        
         xl9 = max(0.0d0,comnew(6))                                             
         xl10 = ltg                                                             
         xl11 = max(0.0d0,data(115)+data(117))                                  
         xl12 = min(xl9,xl11)                                                   
         xl13 = xl10 - xl12                                                     
         xl14 = max(0.0d0,xl1 - xl13)                                           
         xl15 = min(taxinc,brac15)                                              
         xl16 = min(xl14,xl15)                                                  
         xl17 = max(0.0d0,xl1 - xl10)                                           
         xl18 = max(xl16,xl17)                                                  
         xl19 = xl15 - xl16                                                     
         xl20 = xl6                                                             
         xl21 = min(xl19,xl20)                                                  
         sch5 = .05*xl21                                                        
         xl23 = xl19 - xl21                                                     
         sch10 = .1*xl23                                                        
         xl29 = min(xl1,xl13)                                                   
         xl31 = max(0.0d0,xl29 - xl19)                                          
         xl32 = data(176)                                                       
         xl34 = xl32 - xl21                                                     
         xl35 = min(xl31,xl34)                                                  
         sch15 = .15*xl35                                                       
         xl37 = xl31 - xl35                                                     
         sch20 = .2*xl37                                                        
         xl39 = min(xl9,max(0.0d0,data(115)))                                   
         xl40 = xl10 + xl18                                                     
         xl41 = xl1                                                             
         xl42 = max(0.0d0,xl40 - xl41)                                          
         xl43 = max(0.0d0,xl39 - xl42)                                          
         sch25 = .25*xl43                                                       
         xl46 = xl1 - xl18 - xl19 - xl31 - xl43                                 
         sch28 = .28*xl46                                                       
         taxltg = sch5+sch10+sch15+sch20+sch25+sch28                            
c non-gain taxable income for 2003                                              
         faster = xl18*sepret                                                   
         acc = 0.                                                               
         itab = ibeg(nfile)                                                     
2003     itab = itab+1                                                          
         if (faster.le.toptab(itab)) goto 203                                   
         rate = tmrtab(itab)*ratmul                                             
         acc = acc+rate*(toptab(itab)-toptab(itab-1))                           
         goto 2003                                                              
203      continue                                                               
         rate = tmrtab(itab)*ratmul                                             
         taxng = (acc+rate*(faster-toptab(itab-1)))/sepret                      
         bpng = toptab(itab-1)                                                  
         if(faster.le.0) rate = 0.                                              
         if(taxng.le.0) taxng = 0.                                              
      endif                                                                     
      if(lawyr.ge.2004) then                                                    
c line-by-line calculations for the year 2004                                   
         if(data(138).gt.1.0d0) then                                            
            xl2 = data(176)                                                     
            xl3 = data(138)                                                     
c            xl4 = max(0.0d0,data(176)-data(138))+                              
c     &  max(0.0d0,min(data(70),data(70)+data(68))-data(185))                   
            xl4 = 0                                                             
            xl5 = max(0.0d0,xl3 - xl4)                                          
            xl6 = max(0.0d0,xl2 - xl5)                                          
            xl7 = min(data(70),data(70)+data(68))+data(18)                      
            xl8 = min(xl3,xl4)                                                  
            xl9 = max(0.0d0,xl7-xl8)                                            
c           xl10 = xl6 + xl9                                                    
         else                                                                   
            xl6 = data(176)                                                     
            xl9 = max(0.0d0,ltg - xl6)                                          
c            xl10 = ltg                                                         
         endif                                                                  
         xl10 = xl6 + xl9                                                       
         xl11 = max(0.0d0,data(115)+data(117))                                  
         xl12 = min(xl11,xl9)                                                   
         xl13 = xl10 - xl12                                                     
         xl14 = max(0.0d0,taxinc - xl13)                                        
         xl15 = brac15                                                          
         xl16 = min(xl15,taxinc)                                                
         xl17 = min(xl14,xl16)                                                  
         xl18 = max(0.0d0,taxinc-xl10)                                          
         xl19 = max(xl18,xl17)                                                  
         xl20 = xl16 - xl17                                                     
         sch10 = cgrat1*xl20                                                    
         xl21 = min(taxinc,xl13)                                                
         xl22 = xl20                                                            
         xl23 = max(0.0d0,xl21 - xl22)                                          
         sch20 = cgrate*xl23                                                    
         xl25 = min(xl9,data(115))                                              
         xl26 = xl10 + xl19                                                     
         xl27 = taxinc                                                          
         xl28 = max(0.0d0,xl26 - xl27)                                          
         xl29 = max(0.0d0,xl25 - xl28)                                          
         sch25 = .25*xl29                                                       
         xl31 =  xl19 + xl20 + xl23 + xl29                                      
         xl32 = taxinc - xl31                                                   
         sch28 = .28*xl32                                                       
         taxltg = sch10 + sch20 +sch25 + sch28                                  
         faster = xl19*sepret                                                   
         acc = 0.                                                               
         itab = ibeg(nfile)                                                     
c non-gain taxable income for 2004                                              
1000     itab = itab+1                                                          
         if (faster.le.toptab(itab)) goto 201                                   
         rate = tmrtab(itab)*ratmul                                             
         acc = acc+rate*(toptab(itab)-toptab(itab-1))                           
         goto 1000                                                              
201      continue                                                               
         rate = tmrtab(itab)*ratmul                                             
         taxng = (acc+rate*(faster-toptab(itab-1)))/sepret                      
         bpng = toptab(itab-1)                                                  
         if(faster.le.0) rate = 0.                                              
         if(taxng.le.0) taxng = 0.                                              
      endif                                                                     
      if (min(taxinc,brac15).gt.taxin9) then                                    
           if(taxinc.lt.brac15.and.taxin9.lt.1.) r10 = .1                       
           if(taxinc.gt.brac15.and.taxin9.gt.0.) r10 = -.1                      
      endif                                                                     
      if (min(taxinc,cglong).gt.max(0.0d0,                                      
     &              min(taxinc,brac15)-taxin9)) then                            
            if(min(taxinc,brac15) - taxin9.le.0.) then                          
              if(taxinc.lt.cglong) r20 = cgrate                                 
            else                                                                
              if(taxinc.gt.cglong) then                                         
               if(taxinc.gt.brac15.and.taxin9.gt.0.) r20=cgrate                 
               if(taxinc.lt.brac15.and.taxin9.le.0.) r20=-cgrate                
              else                                                              
               if(taxinc.gt.brac15.and.taxin9.gt.0.) r20=2*cgrate               
               if(taxinc.gt.brac15.and.taxin9.lt.1.) r20=cgrate                 
               if(taxinc.lt.brac15.and.taxin9.gt.0.) r20=cgrate                 
              endif                                                             
            endif                                                               
      endif                                                                     
      rate = max(rate,max(r10,r20))                                             
      addtax = 0.                                                               
      if(lawyr.ge.2013.and.cglong.gt.0) then                                    
        if(nfile.eq.1) then                                                     
          if(lawyr.le.2017) topbrk = toptab(23)                                 
          if(lawyr.eq.2018)topbrk = 425800.d0                                   
          if(lawyr.eq.2019)topbrk = 434550.d0                                   
          if(lawyr.eq.2020)topbrk = 441450.d0                                   
          if(lawyr.eq.2021)topbrk = 445850.d0                                   
          if(lawyr.eq.2022)topbrk = 459750.d0 
c Maximum 15-percent rate amounts, same Rev. Procs.
          if(lawyr.eq.2023)topbrk = 492300.d0
          if(lawyr.eq.2024)topbrk = 518900.d0
          if(lawyr.eq.2025)topbrk = 533400.d0
          if(lawyr.ge.2026)topbrk = 545500*xndx/xndxa(2026)
        else if(nfile.eq.3) then                                                
          if(lawyr.le.2017)topbrk = toptab(15)                                  
          if(lawyr.eq.2018)topbrk = 452400.d0                                   
          if(lawyr.eq.2019)topbrk = 461700.d0                                   
          if(lawyr.eq.2020)topbrk = 469050.d0                                   
          if(lawyr.eq.2021)topbrk = 473750.d0                                   
          if(lawyr.eq.2022)topbrk = 488500.d0
          if(lawyr.eq.2023)topbrk = 523050.d0
          if(lawyr.eq.2024)topbrk = 551350.d0
          if(lawyr.eq.2025)topbrk = 566700.d0
          if(lawyr.ge.2026)topbrk = 579600*xndx/xndxa(2026)
        else                                                                    
          if(lawyr.le.2017)topbrk = toptab(7)/sepret                            
          if(lawyr.eq.2018)topbrk = 479000.d0/sepret                            
          if(lawyr.eq.2019)topbrk = 488850.d0/sepret                            
          if(lawyr.eq.2020)topbrk = 496600.d0/sepret                            
          if(lawyr.eq.2021)topbrk = 501600.d0/sepret                            
          if(lawyr.eq.2022)topbrk = 517200.d0/sepret
c separate returns: 276,900 (2023), 291,850 (2024), 300,000 (2025),
c 306,850 (2026), not half the joint amount
          if(lawyr.eq.2023)topbrk = 553850.d0
          if(lawyr.eq.2024)topbrk = 583750.d0
          if(lawyr.eq.2025)topbrk = 600050.d0
          if(lawyr.ge.2026)topbrk = 613700*xndx/xndxa(2026)
          if(sepret.eq.2) then
             if(lawyr.eq.2023)topbrk = 276900.d0
             if(lawyr.eq.2024)topbrk = 291850.d0
             if(lawyr.eq.2025)topbrk = 300000.d0
             if(lawyr.ge.2026)topbrk = 306850*xndx/xndxa(2026)
          endif
        endif                                                                   
        if(taxin9.gt.topbrk) then                                               
           addtax = .05*cglong                                                  
        else if (taxinc.gt.topbrk) then                                         
           addtax = .05*min(taxinc-topbrk,cglong)                               
        endif                                                                   
        taxltg = taxltg + addtax                                                
        if(addtax.gt.0) rate = rate + .05                                       
      endif                                                                     
c 2001 Form 1040 instructions p. 33. Assume no advance payment.
c Apply the dependent worksheet to both Schedule D taxes (25,
c 39 or D-9 lines 15, 36) before comparing them. Leave gains
c at their own rates. Only mstat 8 marks a dependent in CSV.
      if(lawyr.eq.2001.and.data(105).gt.0d0) then
         depcap=filing(int(data(2)),300.,600.,500.,300.)
         regtax=regtax-min(regtax/3d0,depcap)
         taxng=taxng-min(taxng/3d0,depcap)
      endif
      if(regtax.le.taxng+taxltg) then                                           
         tax = regtax  
      else                                                                      
         tax = taxng+taxltg                                                     
         bp = bpng            
      endif                                                                     
      if(extnd(66).gt.0) then                                                   
        tax = regtax                                                            
        rate = regrat                                                           
      endif                                                                     
      if(extnd(93).ne.0d0) then 
         regrat=regrat*extnd(93)
         tax=regtax*extnd(93)
      endif                

      comnew(96) = regtax-tax                                                   
      comnew(90) = bp                                                           
      comnew(152) = at28                                                        
c      write(*,nml)
      return                                                                    
      end                                                                       
