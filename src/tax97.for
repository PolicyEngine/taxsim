c                                                                               
c   ****************************************************************************
c      TRA97                                                                    
c   ****************************************************************************
c                                                                               
      subroutine tax97 (taxinc,sepret,nfile,rate,tax,data,lawyr,brac15,         
     &                  regtax,taxng,taxltg,ltg)                                
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2026)
      double precision ltg                                                      
      dimension data(255), ibeg(3),toptab(18),tmrtab(18)                        
      common /tab97/ top97(18),tmr97(18),ibeg97(3)                              
      common /tab98/ top98(18),tmr98(18),ibeg98(3)                              
      common /tab99/ top99(18),tmr99(18),ibeg99(3)                              
      common /tab00/ top00(18),tmr00(18),ibeg00(3)                              
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common/newshr/comnew(255)                                                 
      integer sepret                                                            
      acc = 0.                                                                  
      cglong = max(0.0d0,ltg-data(115)-data(138))                               
      taxin9 = max(0.0d0,taxinc-cglong)                                         
c                                                                               
      if (lawyr.eq.1997) then                                                   
         do 11 i=1,3                                                            
         ibeg(i) = ibeg97(i)                                                    
11       continue                                                               
         do 12 i=1,18                                                           
         toptab(i) = top97(i)                                                   
         tmrtab(i) = tmr97(i)                                                   
12       continue                                                               
      elseif (lawyr.eq.1998) then                                               
         do 21 i=1,3                                                            
         ibeg(i) = ibeg98(i)                                                    
21       continue                                                               
         do 22 i=1,18                                                           
         toptab(i) = top98(i)                                                   
         tmrtab(i) = tmr98(i)                                                   
22       continue                                                               
      elseif (lawyr.eq.1999) then                                               
         do 31 i=1,3                                                            
         ibeg(i) = ibeg99(i)                                                    
31       continue                                                               
         do 32 i=1,18                                                           
         toptab(i) = top99(i)                                                   
         tmrtab(i) = tmr99(i)                                                   
32       continue                                                               
      elseif (lawyr.eq.2000.or.egtrra.ne.1) then                                
         do 41 i=1,3                                                            
         ibeg(i) = ibeg00(i)                                                    
41       continue                                                               
         do 42 i=1,18                                                           
         toptab(i) = top00(i)*xndxa(lawyr)/xndxa(2000)                          
         tmrtab(i) = tmr00(i)                                                   
42       continue                                                               
      endif                                                                     
                                                                                
      last1 = ibeg(1) + ibeg(3) - ibeg(2) - 1                                   
      tmrtab(last1) = tmrtab(last1) + extnd(18)                                 
      tmrtab(ibeg(1)-1)  = tmrtab(ibeg(1)-1) + extnd(18)                        
      tmrtab(ibeg(3)-1)  = tmrtab(ibeg(3)-1) + extnd(18)                        
                                                                                
      mstat = int(data(2))                                                           
      if(mstat.eq.1) then                                                       
           brac15=toptab(14)                                                    
      else if(mstat.eq.4.or.mstat.eq.7) then                                    
           brac15=toptab(8)                                                     
      else                                                                      
           brac15=toptab(2)/sepret                                              
      endif                                                                     
      itab = ibeg(nfile)                                                        
      faster = taxinc*sepret                                                    
101   itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 100                                      
      rate = tmrtab(itab)                                                       
      acc = acc+rate*(toptab(itab)-toptab(itab-1))                              
      goto 101                                                                  
100   continue                                                                  
      regrat = tmrtab(itab)                                                     
      regtax = (acc+regrat*(faster-toptab(itab-1)))/sepret                      
      bp = toptab(itab-1)                                                       
      if(regtax.le.0) regrat=0.                                                 
c                                                                               
      acc = 0.                                                                  
      itab = ibeg(nfile)                                                        
      faster = taxin9*sepret                                                    
10    itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 200                                      
      rate = tmrtab(itab)                                                       
      acc = acc+rate*(toptab(itab)-toptab(itab-1))                              
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      taxng = (acc+rate*(faster-toptab(itab-1)))/sepret                         
                                                                                
c Without the mill, income can land exactly at zero. Keep
c the bracket on the next dollar. Law87 clears it below zero.
      if(taxng.le.0.and.(extnd(30).lt.1d0.or.taxinc.ne.0d0))
     &   rate=0d0
      bpng = toptab(itab-1)                                                     
c                                                                               
c  if rate eq .15, then taxin9 is below the 15% bracket                         
c                                                                               
      taxltg = 0.                                                               
      if(cglong.gt.0) then                                                      
        taxltg=.1*(max(0.0d0,min(taxinc,brac15/sepret)-taxin9))+                
     & .2*(min(taxinc,cglong)-max(0.0d0,min(taxinc,brac15/sepret)               
     &-taxin9))+.25*data(115)                                                   
      endif                                                                     
c calculations line-by-line Schedule D for the year 1999                        
      if(ltg.gt.0) then                                                         
c data18 is non-schedule D capital gains in agi                                 
         xlin20 = ltg                                                           
         xlin21 = data(138)                                                     
         xlin22 = max(0.0d0,xlin20-xlin21)                                      
         xlin23 = max(0.0d0,data(68)+data(117))                                 
         xlin24 = max(0.0d0,min(data(117),xlin23))                              
         xlin25 = data(115)                                                     
         xlin26 = xlin25 + xlin24                                               
         xlin27 = max(0.0d0,xlin22-xlin26)                                      
         xlin28 = max(0.0d0,taxinc-xlin27)                                      
         xlin29 = min(brac15,taxinc)                                            
         xlin30 = min(xlin28,xlin29)                                            
         xlin31 = max(0.0d0,taxinc-xlin22)                                      
         xlin32 = max(xlin30,xlin31)                                            
         if(ltg.eq.data(18).and.data(18).gt.0) then                             
c Capital gain tax worksheet                                                    
           w3 = max(0.0d0,taxinc - data(18))                                    
           xlin32 = w3                                                          
         endif                                                                  
         acc = 0.                                                               
         itab = ibeg(nfile)                                                     
         faster = xlin32*sepret                                                 
1000     itab = itab+1                                                          
         if (faster.le.toptab(itab)) goto 2000                                  
         rate = tmrtab(itab)                                                    
         acc = acc+rate*(toptab(itab)-toptab(itab-1))                           
         goto 1000                                                              
2000     continue                                                               
         rate = tmrtab(itab)                                                    
         taxng = (acc+rate*(faster-toptab(itab-1)))/sepret                      
         if(taxng.le.0) rate=0.                                                 
         bpng = toptab(itab-1)                                                  
         xlin36 = max(0.0d0,xlin29-xlin28)                                      
         if(ltg.eq.data(18).and.data(18).gt.0) then                             
c Capital gain tax worksheet (page 33 2000 form 1040 instructions)              
           w5 = min(brac15,taxinc)                                              
           if(w3.ge.w5) then                                                    
              w7 = 0.                                                           
           else                                                                 
              w6 = w3                                                           
              w7 = max(0.0d0,w5 - w6)                                           
           endif                                                                
           xlin37 = w7                                                          
         endif                                                                  
         schd10 = .1*xlin36                                                     
         xlin38 = min(taxinc,xlin27)                                            
         xlin40 = xlin38 - xlin36                                               
         if(ltg.eq.data(18).and.data(18).gt.0) then                             
c Capital gain tax worksheet (page 33 2000 form 1040 instructions)              
           if(data(18).eq.w7) then                                              
             w11 = 0.                                                           
           else                                                                 
             w9 = min(taxinc,data(18))                                          
             w11 = max(0.0d0,w9 - w7)                                           
           endif                                                                
           xlin40 = w11                                                         
         endif                                                                  
         schd20 = .2*xlin40                                                     
         xlin42 = min(xlin22,xlin25)                                            
         xlin43 = xlin22 + xlin32                                               
         xlin45 = max(0.0d0,xlin43-taxinc)                                      
         xlin46 = max(0.0d0,xlin42-xlin45)                                      
         schd25 = .25*xlin46                                                    
         xlin49 = xlin32+xlin36+xlin40+xlin46                                   
         xlin50 = taxinc-xlin49                                                 
         schd28 = .28*xlin50                                                    
         if(ltg.eq.data(18).and.data(18).gt.0) then                             
c Capital gain tax worksheet (page 33 2000 form 1040 instructions)              
           schd28 = 0                                                           
         endif                                                                  
         taxltg = schd10 + schd20 + schd25 + schd28                             
      endif                                                                     
      if(regtax.lt.taxng+taxltg) then                                           
         tax = regtax                                                           
      else                                                                      
         tax = taxng+taxltg                                                     
         bp = bpng                                                              
      endif                                                                     
c     comnew(96) =regtax-tax                                                    
      comnew(90) = bp                                                           
c                                                                               
      return                                                                    
      end                                                                       
