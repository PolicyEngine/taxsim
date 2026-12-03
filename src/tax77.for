c                                                                               
c    Second set of Tax table lookup for 1977 and 1978                           
c                                                                               
      subroutine tax77 (taxinc,sepret,nfile,rate,tax)                           
      implicit double precision (A-H,O-Z)                                       
      common /tab77/  ibeg(3),iend(3),toptab(83),tmrtab(83),                    
     &                     acctab(83)                                           
      integer sepret                                                            
      ttax = 0.                                                                 
      atab = 0.                                                                 
      btab = 0.                                                                 
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile) - 1                                                    
10    itab = itab+1                                                             
      atab = toptab(itab)                                                       
      if (faster.le.atab) goto 200                                              
      trate = tmrtab(itab)                                                      
      ttax = ttax+trate*(atab-btab)                                             
      btab = atab                                                               
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = (ttax+rate*(faster-btab))/sepret                                    
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
