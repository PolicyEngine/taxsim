c                                                                               
c     Tax table lookup for 1982                                                 
c                                                                               
      subroutine tax82(taxinc,sepret,nfile,rate,tax)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab82/  toptab(43),tmrtab(43),acctab(44),ibeg(3)                  
      integer sepret                                                            
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile)                                                        
10    itab = itab+1                                                             
      if (faster.le.toptab(itab)) goto 200                                      
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret                  
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
