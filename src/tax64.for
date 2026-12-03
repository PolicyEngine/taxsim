c                                                                               
c   Calculate regular taxes 1964                                                
c                                                                               
      subroutine tax64(tax,rate,nfile,taxinc)                                   
      implicit double precision (A-H,O-Z)                                       
      common /tab64/ toptab(91),tmrtab(91),acctab(92),ibeg(3)                   
      itab=ibeg(nfile)                                                          
      faster=taxinc                                                             
  10  itab=itab+1                                                               
      if(faster.le.toptab(itab)) go to 100                                      
      go to 10                                                                  
  100 continue                                                                  
      rate=tmrtab(itab)                                                         
      tax=acctab(itab)+(faster-toptab(itab-1))*rate                             
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
