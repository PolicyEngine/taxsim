      subroutine nhtax(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)    
      parameter(last=2026,las=2)                                   
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255),rate(1977:2024)
      data rate/46*.05d0,.04d0,.03d0/                                           
      if(law.le.2024) then
         unused=c(1)
         agi =  d(12)+d(14)                                                  
         stded = 0.                                                                
         if(law.ge.1995) then                                                      
            exemp = d(7)*2400.+(d(9)+d(10))*1200.                          
         else if(law.ge.1981.and.law.le.1994) then                                 
            exemp = (d(7)+d(9)+d(10))*1200.                                
         else                                                                      
            exemp = (d(7)+d(9)+d(10))*600.
         endif                                                                     
         taxinc = max(agi-stded-exemp,0.0d0)                                       
         taxbc = taxinc*rate(law)                                                      
         statax=taxbc
      else
         statax=0d0
         pcred = 0.                                                                
         chcr = 0.                                                                 
         credit = 0.                                                               
      endif
      return                                                                    
      end                                                                       
