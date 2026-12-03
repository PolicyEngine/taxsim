c                                                                               
c     Tax table lookup for 1987 incorporates 28% max rate on gains.             
c                                                                               
      subroutine tax87(taxinc,sepret,nfile,rate,tax,data)                       
      implicit double precision (A-H,O-Z)                                       
      dimension data(255)                                                       
      common /tab87/  toptab(18),tmrtab(18),acctab(19),ibeg(3)                  
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      double precision cgflag                                                   
      integer sepret                                                            
      itab = ibeg(nfile)                                                        
      ttab = toptab(itab+3)/sepret                                              
      cglong = min(data(70),data(68)+data(70))                                  
      cglong = max(cglong,0.0d0)                                                
c                                                                               
      if (taxinc.ge.ttab.and.taxinc-cglong.le.ttab) then                        
c                                                                               
c     Tax on income up to 28% bracket plus 28% of excess.                       
c                                                                               
         rate = tmrtab(itab)                                                    
         t28 = (taxinc-ttab)                                                    
         tax = acctab(itab+4)/sepret+.28*t28                                    
         if(t28.gt.0.and.rate.eq.0) rate=.28                                    
      else                                                                      
c                                                                               
c     Tax on non-cg income plus 28% of cg income.                               
c                                                                               
         if (taxinc.lt.ttab) then                                               
            faster = taxinc*sepret                                              
            cgflag = 0.                                                         
         else                                                                   
            faster = (taxinc-cglong)*sepret                                     
            cgflag = 1.                                                         
         endif                                                                  
10       itab = itab+1                                                          
         if (faster .le. toptab(itab)) goto 200                                 
         goto 10                                                                
200      continue                                                               
         rate = tmrtab(itab)                                                    
         tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/                     
     &               sepret                                                     
         if (tax.le.0.) rate = 0.                                               
         tax = tax+.28*cglong*cgflag                                            
         if(cglong.gt.0.and.rate.eq.0) rate=.28                                 
      endif                                                                     
      return                                                                    
      end                                                                       
