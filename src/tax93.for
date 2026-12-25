c                                                                               
c   ****************************************************************************
c    Clinton tax increases for tax year 1993                                    
c   ****************************************************************************
c                                                                               
      subroutine tax93                                                          
     &(taxinc,sepret,nfile,regrat,tax,data,tax36,surtax,short,regtax)           
      implicit double precision (A-H,O-Z)                                       
      dimension data(255)                                                       
      common /tab93/ toptab(18),tmrtab(18),acctab(19),ibeg(3)                   
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common /newshr/ comnew(255)                                               
      integer sepret                                                            
      acc = 0.                                                                  
      cglong = min(data(70),data(68)+data(70))                                  
      itab = ibeg(nfile)                                                        
      bot28 = toptab(itab+1)                                                    
      top28 = toptab(itab+2)                                                    
      taxin2=taxinc                                                             
      pcglg=0.                                                                  
      taxin3 = taxin2                                                           
      faster = taxin3*sepret                                                    
101   itab = itab+1                                                             
      if (faster .le. toptab(itab)) goto 100                                    
         rate=tmrtab(itab)                                                      
         acc=acc+rate*(toptab(itab)-toptab(itab-1))                             
         goto 101                                                               
100      continue                                                               
      regrat = tmrtab(itab)                                                     
      regtax = (acc+regrat*(faster-toptab(itab-1)))/sepret                      
c                                                                               
      acc=0.                                                                    
      itab = ibeg(nfile)                                                        
      if(data(70).gt.0..and.cglong.gt.0..and.                                   
     &    taxin2*sepret.gt.top28) then                                          
        taxin3 = max(taxin2-cglong,bot28)                                       
        faster = (taxin3)*sepret                                                
        pcglg=1.                                                                
10      itab = itab+1                                                           
        if (faster .le. toptab(itab)) goto 200                                  
        rate=tmrtab(itab)                                                       
        acc=acc+rate*(toptab(itab)-toptab(itab-1))                              
        goto 10                                                                 
200     continue                                                                
        rate = tmrtab(itab)                                                     
        taxncg = (acc+rate*(faster-toptab(itab-1)))/sepret                      
        excess = taxin2 - taxin3                                                
        tax = taxncg+.28*excess                                                 
        if(excess.gt.0.and.pcglg.gt.0.and.taxin2-cglong.lt.bot28)               
     &  rate=.28                                                                
        if (tax.le.0.) rate = 0.                                                
      else                                                                      
        tax=regtax                                                              
      endif                                                                     
      tax36 = 0.                                                                
      surtax = 0.                                                               
      itab = ibeg(nfile)                                                        
      itab = itab+1                                                             
      taxnbk = (faster-toptab(itab-1))/sepret                                   
      if(mod(itab,6).eq.4.or.mod(itab,6).eq.5) then                             
         short = (toptab(itab)-faster)/sepret                                   
      else                                                                      
         short = 0.                                                             
      endif                                                                     
      along=toptab(itab)-faster                                                 
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then              
         if(along.eq.0) along=34000                                             
      endif                                                                     
      tax36=0.                                                                  
      surtax=0.                                                                 
      if(mod(itab,6).eq.5) then                                                 
         tax36 = .05*taxnbk                                                     
         surtax = 0.                                                            
      elseif(mod(itab,6).eq.0) then                                             
         tax36 = .05*(faster-toptab(itab-2))/sepret                             
         surtax = .036*taxnbk                                                   
      else                                                                      
         tax36=0.                                                               
         surtax=0.                                                              
      endif                                                                     
      if (tax.le.0.) rate = 0.                                                  
      return                                                                    
      end                                                                       
