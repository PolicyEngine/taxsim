c                                                                               
c   ****************************************************************************
c     TAX TABLE COMPUTATIONS and XYZ TAX TABLES 1960 to 2001                    
c   ****************************************************************************
c                                                                               
c   Calculate regular taxes 1960-63                                             
c                                                                               
      subroutine tax62(tax,rate,nfile,taxinc)                                   
      implicit double precision (A-H,O-Z)                                       
      common /tab62/ toptab(77),tmrtab(77),acctab(78),ibeg(3)                   
      itab=ibeg(nfile)                                                          
      faster=taxinc                                                             
  10  itab=itab+1                                                               
      if(faster.le.toptab(itab)) go to 100                                      
      go to 10                                                                  
  100 continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = acctab(itab)+(faster-toptab(itab-1))*rate                           
      if(tax.le.0) rate=0.                                                      
      return                                                                    
      end                                                                       
