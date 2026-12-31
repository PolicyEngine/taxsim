      subroutine nhtax(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)    
      parameter(last=2025,las=1)                                   
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255),rate(1977:2024)
      data rate/46*.05d0,.04d0,.03d0/                                           
      call omitid(d)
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

c Interest and dividends taxes use the private copy from statax.
c nlaw restored the input and household income still includes it.
      subroutine omitid(d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ dummy(13),extnd(0:100)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      i=int(extnd(49))
c Removing one spouse's share leaves the household total intact.
      if(any(i.eq.[85,86,180,216])) return
      if(.not.((i.ge.11.and.i.le.99).or.i.eq.160.or.
     &   (i.ge.211.and.i.le.215))) return
c Keep the marker present on a CSV return with zero dividends.
      offset=0d0
      if(i.eq.12.and..not.ispuf) offset=.001d0/stflate(d)
      d(i)=offset
      if(i.eq.11) d(85:86)=0d0
      if(i.eq.17) d(216)=0d0
      if(i.eq.82) d(180)=0d0
      d(159)=hhincome(d)
      end
