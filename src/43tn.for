      subroutine tntax(data,comnew,statax,law)                                  
c No income tax 2021+
      implicit double precision (A-H,O-Z)                                       
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension data(255),comnew(255),rate(2016:2021)                           
      data rate/.05d0,.04d0,.03d0,.02d0,.01d0,.0d0/                             
c This line is in here to avoid unused variable error                           
      if(comnew(2).lt.-65435.876) then                                          
         continue                                                               
      endif                                                                     
      rt=.06                                                                    
      mst = int(data(2))                                                        
      agi = data(12)+data(14)                                                   
c     Calculating Taxinc                                                        
      if(law.le.1985) then                                                      
          taxinc=data(12)+data(14)                                              
          statax=rt*taxinc                                                      
c ACIR 1981-82, table 31 note 30.2, exempts income below $25.
c Strip the input offset before comparing cents. Round away
c binary noise at a cent, but keep genuine fractions below it
c (e.g. 24.999). Retain the existing joint multiplier.
          cents=100d0*(taxinc-.001d0)
          if(abs(cents-anint(cents)).le.4*spacing(cents))
     &       cents=anint(cents)
          cutoff=anint(2500d0*data(7))
          if((mst.ne.2.and.data(9).gt.0.and.data(159).le.6000).or.
     &       (mst.eq.2.and.data(9).gt.0.and.data(159).le.10000).or.             
     &       (data(10).gt.0).or.(cents.lt.cutoff))statax=0.
      else if(law.ge.1986.and.law.le.2020) then                                 
          if(law.ge.2016) rt = rate(law)  
          exemp = 1250*data(7)                                                  
          taxinc=max(0.0d0,data(12)+data(14)-exemp)                             
c if int/div income is received jointly by a blind person and a sighted spouse, 
c only one-half(1/2) of the jointly received income will be exempt from tax.    
c The sighted person is entitled to only a $1,250 exemption on a jointly return 
          if(mst.eq.2.and.data(10).lt.2.0d0.and.data(10).gt.0.0d0) then         
            exemp = 1250                                                        
            taxinc=max(0.0d0,(data(12)+data(14))/2-exemp)                       
          endif                                                                 
          statax=taxinc* rt                                                     
          if(law.le.1999) then                                                  
           if((mst.ne.2.and.data(9).gt.0.and.data(159).lt.9000).or.             
     &       (mst.eq.2.and.data(9).gt.0.and.data(159).lt.15000))                
     &        statax=0.                                                         
          else                                                                  
           if((mst.ne.2.and.data(9).gt.0.and.data(159).lt.16200)                
     &    .or.(mst.eq.2.and.data(9).gt.0.and.data(159).lt.27000))               
     &        statax=0.                                                         
          endif                                                                 
          if(data(10).gt.0.)then                                                
c A person who is legally blind is completely exempt from the tax               
            if(mst.ne.2) statax=0.                                              
            if(mst.eq.2.and.data(10).lt.2.0d0)statax=0.                         
          endif                                                                 
      else                                                                      
c No statax 2021+                                                               
        statax = 0.d0                                                           
      endif                                                                     
      return                                                                    
      end                                                                       
