c                                                                               
c     Tax table lookup for 1983                                                 
c                                                                               
      subroutine tax83(taxinc,sepret,nfile,rate,tax)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab83/  toptab(46),tmrtab(46),acctab(47),ibeg(3)                  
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
c Tax through the boundary uses this bracket. The next cent
c uses the following bracket, including at the zero bracket.
      if(abs(faster-toptab(itab)).le.1.d-9.and.
     &   itab.lt.size(tmrtab)) rate = tmrtab(itab+1)
      return                                                                    
      end                                                                       
