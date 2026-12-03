c                                                                               
c   Calculate regular taxes 1977-78                                             
c                                                                               
      subroutine rtax77(tax,rate,nfile,sepret,taxinc)                           
      implicit double precision (A-H,O-Z)                                       
      common /l6077/ toptab(89),tmrtab(89),acctab(90),ibeg(3)                   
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
