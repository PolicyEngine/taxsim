      subroutine eitcr(data,lawyr,agi,earny,earncr,rtbs)                        
c remove code before eicage, move eligibility to top, return if not elig
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2026,las=1)
      logical in,age19ok,age25ok
      common /newshr/ comnew(255)                                               
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      dimension data(255)                                         
      double precision modagi
c                                                                               
c    ***************************************************************************
c       EITC   Earned Income Tax Credit Parameters                              
c       crmax :  maximum eitc (adjusted for inflation)                          
c       ymax  :  beginning of eitc phaseout   (2001 levels are 2000 levels      
c       rtbase:  phasein rate = rtbase         adjusted by assumed inflation    
c       rtless:  phaseout rate = rtless        of 2 percent)                    
c    ***************************************************************************
c     (&=zero dependents,  1=one dependent,  2=two plus dependents)             
c                                                                               
      dimension  crmaxa(0:3,1:2),   ymaxa(0:3,1:2)                              
      dimension rtb(1987:last,0:3), rtl(1987:last,0:3)                          
      dimension amaxa(0:3,1:2)                                                  
      common/cineic/ineicdep                                               
      dimension xxx(1000)

      namelist/eitcrnml/mstat,rtbs,rtlw,ym,crm,am,eicpo,
     &  disqy,earny,peic,reic,earncr,nearn,modagi,
     & d17,dylim
      disqy=0d0

c  Marital status and sepret                                                    
      mstat = int(data(2))                                                             
      sepret=1                                                                  
      if(mstat.eq.3.or.mstat.eq.6) sepret=2                                     
      if(lawyr.ge.1996) dylim = dy(lawyr)
      do i=0,3                                                           
         do j=1,2                                                           
           crmaxa(i,j)  = crmax (lawyr,i,j)                                        
c           ymaxa(i,j)   = ymax  (lawyr,i,j)                                          
           amaxa (i,j)  = amax  (lawyr,i,j)                                        
           rtb(lawyr,i) = rtbase(lawyr,i)                                        
           rtl(lawyr,i) = rtless(lawyr,i)                                        
         enddo                                                               
      enddo                                                               

c    EARNED INCOME TAX CREDIT                                                   
c    crmaxa = credit max      ymaxa = beginning of phaseout range               
c    rtbase = credit rate    rtless = phaseout rate                             
c    ieic = 0, 1, or 2 dependents.                                              
c    after 1999, income limits are indexed by 3% but rates are left unchanged   
c    data106 is children at home, data107 is children away from home            
c    AGI and EARNED are limited by amax for eligibility of EIC                  
      earncr = 0.                                                               
c Indicator for EIC Phase-out                                                   
      peic = 0.                                                                 
      reic = 0                                                                  
      am = 0.                                                                   
      ym = 0.                                                                   
      dep = 2.
      crm=0d0                                                                  
      if(lawyr.ge.2009) dep = 3. 
      ieic = int(max(0.0d0,                                                     
     & min(data(8)-data(209),data(8)-data(107)-data(108),dep)))                 
      if(lawyr.ge.1994) ieic = int(min(dep,data(203)))
      if(data(255).eq.1.d0) ieic=int(data(203))                               
      if(extnd(25).gt.0.d0) ieic=min(ieic,int(extnd(25)))
      if(extnd(25).eq.-1.d0)ieic=0
      ieic=min(ieic,3)
c Number of earners: separate returns and dependent returns -- no EIC.          
      nearn=0                                                                   
      if (data(7).eq.1.and.sepret.eq.1) nearn=1                                 
      if (mstat.eq.2) nearn=2                                                   
      modagi = agi                                                              
      if(comnew(6).lt.0.and.lawyr.le.2002) modagi = modagi - comnew(6)          
      if(comnew(8).lt.0.and.lawyr.le.2002) modagi = modagi - comnew(8)          
      d17 = data(17)+data(211)+data(214)+data(212)+data(215)+data(213)          
      if(lawyr.eq.1997.and.d17.lt.0) modagi = modagi - .5*d17                   
      if(lawyr.gt.1997.and.d17.lt.0.and.lawyr.le.2002)                          
     & modagi = modagi - .75*d17                                                

      rtbs=0d0
      if(nearn.eq.0) then                                                       
         earncr = 0.d0                                                          
      else if (nearn.gt.0) then                                                 
c EITC parameters                                                               
         rtbs = rtbase(lawyr,ieic)                                                 
         rtlw = rtless(lawyr,ieic)                                                 
         ym = ymaxa(ieic,nearn)                                                 
         crm = crmaxa(ieic,nearn)                                               
         am = amaxa(ieic,nearn)                                                 
c Earned Income for EITC purposes is earny                                      
         if(extnd(89).gt.0) earny = data(98)                                    
         earncr=min(rtbs*earny,crm)
         if(earncr.lt.crm.and.max(modagi,earny).lt.ym) then                     
           peic = 1.                                                            
           reic = -rtbs*comnew(91)                                              
         endif                                 
         eicpo=0d0                                 
         if (modagi.gt.ym.or.earny.gt.ym) then                                  
            eicpo =  rtlw*max(0.0d0,max(modagi,earny)- ym)
            earncr= min(earncr,max(0.0d0,crm - eicpo)) 
            if(earncr.gt.0) then                                                
              peic = 1.                                                         
              reic = rtlw*comnew(91)
            endif                                                               
         endif
         reic=reic*100                                                          
         if (lawyr.le.1993.and.ieic.eq.0) then                                  
          earncr = 0.                                                           
         else                                                                   
           if (modagi.gt.ym+crm/rtlw.or.earny.gt.ym+crm/rtlw)earncr=0.
         endif                     
         if ((modagi.gt.am+20.or.earny.gt.am+20).and.earncr.gt.10) then         
c        stop 144                                                               
         endif
         if(extnd(30).eq.0.and.modagi.lt.0) earncr = 0
         if(earncr.le.0) earncr = 0.                          
         if(lawyr.lt.1994.and.data(8).eq.0) earncr = 0.                         
         if(data(202).lt.0.or.data(197).lt.0.) earncr = 0.
         if(data(105).gt.0.and.lawyr.ge.1991) earncr = 0.
c Separate returns are not eligible for EIC                                     
c 2021 you may qualify for EITC if filing sepatate                              
         if(sepret.eq.2.and.lawyr.ne.2021) earncr = 0.
c Disqualified Income for years 1997+                                           
         if(lawyr.ge.1996) then                                                 
          disqy =  max(0.0d0,comnew(6))+comnew(4)+data(14)+                     
     &    max(0.0d0,data(73))+max(0.0d0,data(74))+max(0.0d0,data(75))+          
     &    max(0.0d0,data(76))+max(0.0d0,data(77))+max(0.0d0,data(78))+          
     &    max(0.0d0,data(79))+max(0.0d0,data(19))                               
          comnew(179)=disqy        
          dyeic = 0. 
          if(disqy.gt.dylim) then                                               
c extnd(56) turns off the smoothing of the EIC with respect to property income  
             if(extnd(30).eq.1) then                                            
               earncr = 0.                                                      
             else                                                               
               earncr = max(0.0d0,earncr-(disqy-dylim))
             endif                                                              
             dyeic = 1.                                                         
          endif                                                                 
         endif
c extnd(13) is in use for webcalc to turn off the EITC                          
         if(extnd(13).ne.0.0d0) earncr = 0.
c 2020 Maine eic eligibility includes childless people 18-24 y.o.               
c NJ needs eic before age cutoffs
c age eligibility
         comnew(117) = peic                                                     
         comnew(118) = reic
      endif                        
      bpeic = max(0.0d0,earny-am)                                               
      if(earncr.gt.0) then                                                      
          if(earny.gt.0.and.earny.le.crm/rtbs) then                             
             bpeic = earny
          else if(earny.gt.crm/rtbs.and.earny.le.ym) then                       
             bpeic = earny - crm/rtbs
          else if(earny.gt.ym.and.earny.le.am) then                             
             bpeic = earny - ym                        
          endif                                                                 
      endif                        
      bppeic = comnew(29) - (earny - bpeic)                                     
      comnew(162) = bppeic                                                      
      if(int(extnd(30)).eq.160) write(*,eitcrnml)
      return                                                                    
      end                                                                       
