c                                                                               
c     Tax table lookup for 1988 to 1990                                         
c                                                                               
      subroutine tax88(taxinc,sepret,nfile,rate,tax)                            
      implicit double precision (A-H,O-Z)                                       
      common /tab88/   toptab(9),tmrtab(9),acctab(10),ibeg(3)                   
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
      if (tax.le.0.) rate = 0.                                                  
      return                                                                    
      end                                                                       
