c                                                                               
c   ****************************************************************************
c    Clinton tax increases for years beginning in 1994                          
c   ****************************************************************************
c                                                                               
      subroutine tax94                                                          
     &(taxinc,sepret,nfile,rate,tax,data,tax36,surtax,short,lawyr,              
     & regtax)                                                                  
      implicit double precision (A-H,O-Z)                                       
      dimension data(255), ibeg(3),toptab(18),tmrtab(18)                        
      common /tab94/ top94(18),tmr94(18),ibeg94(3)                              
      common /tab95/ top95(18),tmr95(18),ibeg95(3)                              
      common /tab96/ top96(18),tmr96(18),ibeg96(3)                              
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /newshr/ comnew(255)                                               
      integer sepret                                                            
      acc = 0.                                                                  
      cglong = 0.                                                               
      if (data(70).gt.0.)                                                       
     &    cglong = max(0.0d0,min(data(70),data(68)+data(70)))                   
c                                                                               
      if (lawyr.eq.1994) then                                                   
         do 11 i=1,3                                                            
         ibeg(i) = ibeg94(i)                                                    
11       continue                                                               
         do 12 i=1,18                                                           
         toptab(i) = top94(i)                                                   
         tmrtab(i) = tmr94(i)                                                   
12       continue                                                               
      elseif (lawyr.eq.1995) then                                               
         do 21 i=1,3                                                            
         ibeg(i) = ibeg95(i)                                                    
21       continue                                                               
         do 22 i=1,18                                                           
         toptab(i) = top95(i)                                                   
         tmrtab(i) = tmr95(i)                                                   
22       continue                                                               
      elseif (lawyr.eq.1996) then                                               
         do 31 i=1,3                                                            
         ibeg(i) = ibeg96(i)                                                    
31       continue                                                               
         do 32 i=1,18                                                           
         toptab(i) = top96(i)                                                   
         tmrtab(i) = tmr96(i)                                                   
32       continue                                                               
      endif                                                                     
c                                                                               
      itab = ibeg(nfile)                                                        
      bot28 = toptab(itab+1)                                                    
      top28 = toptab(itab+2)                                                    
      taxin3 = 0                                                                
      excess = 0.                                                               
      faster =taxinc*sepret                                                     
10    itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 200                                      
      rate=tmrtab(itab)                                                         
      acc=acc+rate*(toptab(itab)-toptab(itab-1))                                
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      regtax = (acc+rate*(faster-toptab(itab-1)))/sepret                        
      regrat = rate                                                             
      tax = regtax                                                              
      acc = 0.                                                                  
      if(cglong.gt.0) then                                                      
         itab = ibeg(nfile)                                                     
         bot28 = toptab(itab+1)                                                 
         top28 = toptab(itab+2)                                                 
         taxin3 =max(bot28/sepret,taxinc-cglong)                                
         faster = taxin3*sepret                                                 
         excess=max(0.0d0,taxinc - taxin3)                                      
101      itab = itab+1                                                          
         if (faster.le.toptab(itab)) goto 2001                                  
         rate=tmrtab(itab)                                                      
         acc=acc+rate*(toptab(itab)-toptab(itab-1))                             
         goto 101                                                               
2001     continue                                                               
         rate = tmrtab(itab)                                                    
         if((acc+rate*(faster-toptab(itab-1)))/sepret+.28*excess.lt.            
     & regtax) then                                                             
          tax=(acc+rate*(faster-toptab(itab-1)))/sepret+.28*excess              
          if(bot28/sepret.gt.taxinc-cglong) rate=0.28                           
         endif                                                                  
      endif                                                                     
      tax36 = 0.                                                                
      surtax = 0.                                                               
      short = 0.                                                                
      taxnbk = (faster-toptab(itab-1))/sepret                                   
      if(mod(itab,6).eq.4.or.mod(itab,6).eq.5) then                             
         short = (toptab(itab)-faster)/sepret                                   
      endif                                                                     
      along=toptab(itab)-faster                                                 
      if(data(70).gt.0.and.cglong.gt.0.and.taxinc*sepret.gt.top28) then         
         if(along.eq.0) along=34000                                             
      endif                                                                     
      if(mod(itab,6).eq.5) then                                                 
         tax36 = .05*taxnbk                                                     
         surtax = 0.                                                            
      elseif(mod(itab,6).eq.0) then                                             
         tax36 = .05*(faster-toptab(itab-2))/sepret                             
         surtax = .0360*taxnbk                                                  
      endif                                                                     
c      if (tax.le.0.) rate = 0.                                                 
      return                                                                    
      end                                                                       
