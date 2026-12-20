      subroutine tntax(data,comnew,statax,law)                                  
c No income tax 2021+
      implicit double precision (A-H,O-Z)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension data(255),comnew(255),rate(2016:2021)                           
      data rate/.05d0,.04d0,.03d0,.02d0,.01d0,.0d0/                             
c This line is in here to avoid unused variable error                           
      if(comnew(2).lt.-65435.876) then                                          
         continue                                                               
      endif                                                                     
      divoff=merge(0d0,.001d0,ispuf)
      rt=.06                                                                    
      mst = int(data(2))                                                        
      agi = data(12)+data(14)                                                   
c     Calculating Taxinc                                                        
      if(law.le.1985) then                                                      
c ACIR 1981-82, table 31 note 30.2. Exempt income below $25.
c Use actual dividend income. Scale the comparison by both
c terms since negative interest can nearly cancel dividends.
          agi=(data(12)-divoff)+data(14)
          taxinc=agi
          rt=.06d0
          statax=rt*taxinc
          tol=64d0*epsilon(agi)*(abs(data(12)-divoff)
     &                           +abs(data(14)))
          cutoff=25.d0*data(7)
          if(data(10).gt.0.or.cutoff-taxinc.gt.tol) statax=0.d0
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
          if(data(10).gt.0.)then                                                
c A person who is legally blind is completely exempt from the tax               
            if(mst.ne.2) statax=0.                                              
            if(mst.eq.2.and.data(10).lt.2.0d0)statax=0.                         
          endif                                                                 
      else                                                                      
c No statax 2021+                                                               
        statax = 0.d0                                                           
      endif                                                                     

c TCA 67-2605, later 67-2-104(b). The all-source income limit
c includes alimony. Recompute it because d(159) already includes
c the marginal increment for mtr=21. Keep the Hall tax base intact.
      if(law.le.2020.and.data(9).gt.0d0) then
         total=hhincome(data)-divoff
         if(int(extnd(49)).ne.21) total=total+max(0d0,data(21))
         select case(law)
         case(:1977)
            cap=merge(6000d0,4800d0,mst.eq.2)
         case(1978:1985)
            cap=merge(10000d0,6000d0,mst.eq.2)
         case(1986:1998)
            cap=merge(15000d0,9000d0,mst.eq.2)
         case(1999)
            cap=merge(23000d0,14000d0,mst.eq.2)
         case(2000:2011)
            cap=merge(27000d0,16200d0,mst.eq.2)
         case(2012)
            cap=merge(37000d0,26200d0,mst.eq.2)
         case(2013:2014)
            cap=merge(59000d0,33000d0,mst.eq.2)
         case default
            cap=merge(68000d0,37000d0,mst.eq.2)
         end select
         if(total.le.cap+64d0*spacing(cap)) statax=0d0
c From 2018 the exemption at age 100 has no income ceiling.
         if(law.ge.2018.and.max(data(205),data(206)).ge.100d0)
     &      statax=0d0
      endif
      return                                                                    
      end                                                                       
