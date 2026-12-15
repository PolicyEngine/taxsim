        subroutine detax(d,c,statax,law)
        implicit double precision(a-h,o-z)
        dimension d(255),c(255)
        if(law.le.2023) then 
           call detax77(d,c,statax,law)
        elseif(law.ge.2024) then 
           call detax24(d,c,statax,law)
        endif
        return 
        end

        subroutine detax24(d,c,statax,law)                                  
c guessed at 2024 chlim
c energy efficiency rebate (d(38)) should probably be ignored.
c salt seems confused
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      integer sep                                                               
      logical in,sepc
      common/mrhc/mrh
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/xcom/x(55)
      
       namelist/de08/agi,agih,agiw,agip,agin,agit,agis,
     & x1t,x1s,x5,x7,x8t,x8s
     & taxinc,taxbc,ssbent,ssbens,
     & xitded,deduch,deducw,taxinh,taxinw,stath,statw,
     & sepctax,sjntbc,eicnon,eicref,stataxnon,stataxref
      dimension tab24(2,7)
      dimension d(255),c(255)          
c      dimension pns(2024:last)        
c      data pns/las*12500.d0/                               
      data chlim/las*4000.d0/                                 

      data tab24/
     &  2000d0,  0d0,  5000d0,2.2d0, 10000d0,3.9d0,
     & 20000d0,4.8d0, 25000d0,5.2d0, 60000d0,5.55d0, 
     &    1d20,6.6d0/

      taxinh=0.
      taxinw=0.
      statw=1d20
      stath=1d20
      rt=0.                                                                     
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      phas92=100000.d0/sep                                                      

c Pension exclusion
      pension=d(20)+d(72)
      bexp=d(9)+d(10)
      call penalloc(d,pension,55,x1t,x1s)
      x5=(d(12)+d(14)+c(6))/max(1d0,d(7))
      x7=12500
      if(d(205).lt.60) then 
         x8t=min(x1t,2000d0)
      else
         x6t=x1t+x5
         x8t=min(x6t,x7)
      endif
      if(d(206).lt.60) then 
         x8s=min(x1s,2000d0)
      else
         x6s=x1s+x5
         x8s=min(x6s,x7)
      endif
      penex=x8t+x8s

c Social Security Benefits
      call penalloc(d,c(79),55,ssbent,ssbens)
      exclt=0
      excls=0
      call splitagi(c(2),exclt,excls,d,c,agip,agin)
      agih=max(0d0,agip)
      agiw=max(0d0,agin)
      agit=agih-x8t-ssbent
      agis=agiw-x8s-ssbens
c   AGI                     
      agi=c(2)-c(79)-penex

c Standard Deduction                                                                
c 30 Del. C. 1108(a)(3) gives a dependent the single deduction.
      stded=3250d0*max(1d0,d(7))
c      if(int(d(2)).eq.4) stded=6500
      stded=stded+(bexp*2500.)                                               
c Itemized deductions                                                           
c 30 Del. C. 1109(a) starts from the federal itemized deductions, so the
c taxes other than Delaware income tax keep the IRC 164(b)(6) limit:
c $10,000 through 2024; from 2025 the 164(b)(7) amount, $40,000 less 30%
c of AGI over $500,000, not below $10,000. A separate return gets half the
c amount, figured on half the threshold ($250,000).
      saltlm=10000d0
      if(law.ge.2025) saltlm=max(10000d0,40000d0-.3d0*max(0d0,
     &   c(2)-500000d0/sep))
      sttax = min(saltlm/sep,d(51)+d(52)+d(54)+d(55))
      xitded = c(20)+sttax
     & +d(56)+d(57)+d(53)+d(58)+d(59)+d(60)+max(0d0,d(61)-.1d0*c(2))
      xitded = xitded+d(34)
      deduc = max(stded,xitded)

c Taxable Income
      taxinc = max(0.0d0,agi-deduc)

c Tax
      call look(tab24,taxinc,7,n,sjntbc,1d0,0d0,rt,d)

c Personal Exemption Credit (part 1)
      pcr=110d0
      numd=d(8)
      numt=1
c 30 Del. C. 1110(b)-(c) preserves the separate age credit.
      if(d(105).gt.0d0) numt=0
      if(d(205).ge.60d0) numt=numt+1
      nums=0
      if(int(d(7)).eq.2) nums=1
      if(d(206).ge.60d0) nums=2
      gcred=min(sjntbc,(numd+numt+nums)*pcr)

c Non-refundable Child Care Credit since 1987 
      chcr=.5d0*c(53)

C Separate filing
      sepctax=2e9
      sepcchcr=0
      if(mst.eq.2) then 
         if(xitded.gt.stded.and.agi.gt.0) then
            deduch=xitded*agih/agi
            deducw=xitded*(agi-agih)/agi
         else
            deduch=3250
            deducw=3250
            if(d(205).ge.65) deduch=deduch+2500
            if(d(206).ge.65) deducw=deducw+2500
         endif
         taxinh=max(0d0,agit-deduch)
         taxinw=max(0d0,agis-deducw)
         call look(tab24,taxinh,7,n,stath,1.0d0,0.0d0,rt,d)
         call look(tab24,taxinw,7,n,statw,1.0d0,0.0d0,rt,d)
         sepctax=stath+statw
c Optimal allocation of Personal Exemption Credit (part 2)
         maxt=numt+numd
         statt=max(0d0,stath-pcr*(numt+numd))
         stats=max(0d0,statw-pcr*nums)
         do i=numt,maxt
            ii=i
            gcredt=pcr*i
            gcreds=pcr*(numt+nums+numd-i)
            stat1=max(0d0,stath-gcredt)
            stat2=max(0d0,statw-gcreds)
            if(stat1+stat2.le.statt+stats) then 
               statt=stat1
               stats=stat2
            endif
         enddo
         sepcchcr=min(chcr,stath,statw)
         sepctax=statt+stats      
      endif

c Non-refundable Credits
      sjntaft=sjntbc-gcred-chcr
      sepccredno=sepcchcr
      sepcaft=sepctax-sepccredno

c Choose optimal filing status
      if(sepcaft.lt.sjntaft) then
         taxbc=sepctax 
         statax=sepcaft
         sepc=.true.
      else
         taxbc=sjntbc
         statax=sjntaft
         sepc=.false.
      endif
c since 2006, EITC - non-refundable                                             
c maybe this should allow for separate/combined return
      eicref=.045d0*c(59)
      eicnon=min(statax,.20d0*c(59))
      stataxnon=max(0d0,statax-eicnon)
      stataxref=statax-eicref
      if(stataxnon.lt.stataxref) then 
         earncr=eicnon
      else
         earncr=eicref
      endif
      statax=statax-earncr
      rebate=0.d0            
      if(int(extnd(30)).eq.108) write(*,de08)
      return                                                                    
      end                 
