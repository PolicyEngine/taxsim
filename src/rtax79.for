c                                                                               
c   Calculate regular taxes 1979                                                
c                                                                               
      subroutine rtax79(tax,rate,nfile,sepret,taxinc)                           
      implicit double precision (A-H,O-Z)                                       
      common /l6079/ toptab(52),tmrtab(52),acctab(53),ibeg(3)                   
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
