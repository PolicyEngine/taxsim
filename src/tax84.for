c                                                                               
c     Tax table lookup for 1984-1986                                            
c                                                                               
      subroutine tax84(taxinc,sepret,nfile,rate,tax)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab84/  toptab(49),tmrtab(49),acctab(50),ibeg(3)                  
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      integer sepret                                                            
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile)                                                        
10    itab = itab+1                                                             
      if (faster.le.xndx*toptab(itab)) goto 200                                 
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
      tax = (xndx*acctab(itab)+rate*(faster-xndx*toptab(itab-1)))/              
     &            sepret                                                        
      if(tax.le.0) rate=0.                                                      
c Tax through the boundary uses this bracket. The next cent
c uses the following bracket, including at the zero bracket.
      if(abs(faster-xndx*toptab(itab)).le.1.d-9.and.
     &   itab.lt.size(tmrtab)) rate = tmrtab(itab+1)
      return                                                                    
      end                                                                       
