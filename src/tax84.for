c                                                                               
c     Tax table lookup for 1984-1986                                            
c                                                                               
      subroutine tax84(taxinc,sepret,nfile,rate,tax,lawyr)
      implicit double precision (A-H,O-Z)                                       
      common /tab84/ toptab(49,1984:1986),tmrtab(49),
     &               acctab(50,1984:1986),ibeg(3)
      integer sepret,lawyr
      faster = taxinc*sepret                                                    
      itab = ibeg(nfile)                                                        
10    itab = itab+1                                                             
      if (faster.le.toptab(itab,lawyr)) goto 200
      goto 10                                                                   
200   continue                                                                  
      rate = tmrtab(itab)                                                       
c Subtract the threshold in cents to preserve fractional dollars
c at display ties (e.g. $28,920.05 on 1986 Schedule X). Do not
c round the tax before the marginal calculation.
      bottom = toptab(itab-1,lawyr)
      over = faster-bottom
      if(lawyr.ge.1985) over = (100.d0*faster-100.d0*bottom)/100.d0
      tax = (acctab(itab,lawyr)+rate*over)/sepret
      if(tax.le.0) rate=0.                                                      
c Tax through the boundary uses this bracket. The next cent
c uses the following bracket, including at the zero bracket.
      if(abs(faster-toptab(itab,lawyr)).le.1.d-9.and.
     &   itab.lt.size(tmrtab)) rate = tmrtab(itab+1)
      return                                                                    
      end                                                                       
