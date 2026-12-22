      subroutine nhtax(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)    
      parameter(last=2025,las=1)                                   
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255),rate(1977:2024)
      data rate/46*.05d0,.04d0,.03d0/                                           
      if(law.le.2024) then
         unused=c(1)
         agi =  d(12)+d(14)                                                  
         stded = 0.                                                                
c RSA 77, 1981 ch. 314 and 1995 ch. 188. Each resident gets
c the base exemption, including a dependent. DP-10 lines 6, 8.
c https://www.revenue.nh.gov/sites/g/files/ehbemt736/files/
c documents/dp-10-instructions-2024.pdf#page=6
         filers=max(1d0,d(7))
         if(law.ge.1995) then                                                      
            exemp = filers*2400.+(d(9)+d(10))*1200.
         else if(law.ge.1981.and.law.le.1994) then                                 
            exemp = (filers+d(9)+d(10))*1200.
         else                                                                      
            exemp = (filers+d(9)+d(10))*600.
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
