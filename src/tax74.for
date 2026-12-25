c                                                                               
c   Calculate regular taxes 1971-1976                                           
c                                                                               
      subroutine tax74(tax,rate,nfile,sepret,taxinc)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab74/ toptab(86),tmrtab(86),acctab(87),ibeg(3)                   
      integer sepret                                                            
      itab=ibeg(nfile)                                                          
      faster=taxinc*sepret                                                      
  10  itab=itab+1                                                               
      if(faster.le.toptab(itab)) go to 100                                      
      go to 10                                                                  
  100 continue                                                                  
      rate=tmrtab(itab)                                                         
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret                    
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
