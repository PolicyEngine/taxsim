c                                                                               
c     Tax table lookup for 1991 incorporates 28% max rate on gains.             
c                                                                               
      subroutine tax91(taxinc,sepret,nfile,rate,tax,data,regtax)                
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2026)
      dimension data(255)                                                       
      common /tab91/  toptab(12),tmrtab(12),acctab(13),ibeg(3)                  
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
                                                                                
      common /newshr/ comnew(255)                                               
      integer sepret                                                            
      itab = ibeg(nfile)                                                        
      bot28 = toptab(itab+1)/sepret                                             
      top28 = toptab(itab+2)/sepret                                             
      acc = 0                                                                   
c                                                                               
c index to 1991 levels                                                          
c                                                                               
      pcglg=0                                                                   
c      blowup = xndx/1.124                                                      
      blowup = xndx/xndxa(1991)                                                 
                                                                                
      cglong = min(data(70),data(68)+data(70))/blowup                           
      taxin2 = taxinc/blowup                                                    
      taxin3 = taxin2                                                           
      faster = taxin3*sepret                                                    
                                                                                
                                                                                
101   itab = itab+1                                                             
      if (faster .le. toptab(itab)) goto 100                                    
      acc = acc+tmrtab(itab)*(toptab(itab)-toptab(itab-1))                      
      goto 101                                                                  
100   continue                                                                  
      rate = tmrtab(itab)                                                       
      regtax = (acc+rate*(faster-toptab(itab-1)))/sepret                        
                                                                                
      regtax = regtax*blowup                                                    
                                                                                
      if (regtax.le.0.) rate = 0.                                               
      acc=0.                                                                    
      itab = ibeg(nfile)                                                        
      if(data(70).gt.0..and.cglong.gt.0..                                       
     &               and.taxin2.gt.top28) then                                  
        taxin3 = max(taxin2-cglong,bot28)                                       
        faster = taxin3*sepret                                                  
        pcglg=1                                                                 
10      itab = itab+1                                                           
        if (faster .le. toptab(itab)) goto 200                                  
        acc = acc+tmrtab(itab)*(toptab(itab)-toptab(itab-1))                    
        goto 10                                                                 
200     continue                                                                
        rate = tmrtab(itab)                                                     
        tax = (acc+rate*(faster-toptab(itab-1)))/sepret                         
        excess = taxin2 - taxin3                                                
        tax = tax+.28*excess                                                    
        if(excess.gt.0.and.pcglg.gt.0.and.taxin2-cglong.lt.bot28)               
     &  rate=.28                                                                
        tax = tax*blowup                                                        
        if (tax.le.0.) rate = 0.                                                
      else                                                                      
        tax=regtax                                                              
      endif                                                                     
      return                                                                    
      end                                                                       
