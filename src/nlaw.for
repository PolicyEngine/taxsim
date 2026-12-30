c   ****************************************************************************
c   copied from fed22a.for on 01.04.2023                                                                            
c   2018 NEW Tax law (Trump)             !!   setax = comnew(175)  !!           
c   FEDERAL TAX LAW  1960 to 2023           do not rename c150 (Inna 09.07.2016)
c   Modified 06/10/2022  extnd(91)          National Bureau of Economic Research
c   12/16/2019 updates for Social Security maximum tax earnings                 
c   03/27/2020 updates for qbi (d211) and sstb (d212)                           
c   01/11/2021 recovery credit (EEPE1 & EEPE2)                                  
c   01/12/2021 2021 tax actual numbers                                          
c   02/04/2021 cash contributions updates for CARES                             
c   03/23/2021 unemployment income exclusion update for 2020                    
c   04/15/2021 < $150k AGI limit for the unemployment compensation exclusion    
c   04/21/2021 exact amounts for QBID phaseouts for 2019(including separate retu
c   05/20/2021 additional part of non-refundable 2021 CTC                       
c   11/14/2021 data(216) se income of Secondary Taxpayer, data(17) total se inco
c   11/18/2021 2022 actual numbers https://taxfoundation.org/2022-tax-brackets/ 
c   11/19/2021 2021 disqualified invest income is up to $10000(from $3650 in 202
c   01/20/2022 2021 Recovery Rebate Credit                                      
c   09/12/2022 2014+ Premium Tax Credit
c   11/22/2022 2023 actual numbers https://taxfoundation.org/2023-tax-brackets/
c   01/04/2023 improvement for sstax -- c(198) setax for QBI; c(199) setax for SSTB  
c   ****************************************************************************
c                                                                               
      subroutine nlaw(data,lawyr)                                     
      parameter(last=2026)          
      implicit double precision (A-H,O-Z)                                       
      common /newshr/ comnew(255)                                               
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      dimension data(255)                                                       
      dimension divparts(2),wageparts(2)
      logical in,tableamt,qss,reprice
      double precision initial(255)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      common/fedctc/ctcred
      save /fedctc/
      integer lawyr                                                             
c Direct federal calculations start without a sales tax election.
      sales=0d0
      go to 2
c Schedule A line 5a and Form 8960 line 9b use the same election.
      entry nlaw_salt(data,lawyr,election)
      sales=election
2     continue
      do 1 i=1,255                                                              
      comnew(i)=0.                                                              
1     continue                                                                  
      comnew(208)=sales
      if (lawyr.lt.1960.or.lawyr.gt.last) then                                  
         write (*,*) 'LAWYR ',lawyr,'  must be in range [1960 ..',last            
        stop 666                                                                
      endif
      call sstax(data,comnew,lawyr)                                                    
c The CSV reader turns a surviving spouse (mstat=5) with a
c dependent into a head of household. Use 5 for federal law
c (IRC 1(a), 2(a) and 63(c)(2)), then give the states 4 again.
      qss=isexe.and.int(data(2)).eq.4.and.x(4).eq.5d0
      if(qss) data(2)=5d0
      mstat = int(data(2))
      if (mstat.lt.1.or.mstat.gt.7) then                                        
c        write(*,*) 'Marital Status must be in range [1..7] '                      
c        write(*,*) 'Year',data(103),' Value',mstat,' Record',data(100)           
      continue                                                                  
      endif                                                                     
c      data(3) = 1.                                                             
c      if(mstat.eq.3.or.mstat.eq.6) data(3) = 2.                                
      i = int(extnd(49))
c Slot 253 is private to the standard trial. Use 56 for interest.
      if(i.eq.253.and.in(lawyr,1983,1986)) i=0
      call stateyears(lawyr+int(extnd(79)),int(extnd(21)),
     &                istlaw,lawst)
c Count the original ages before option 49 can remove one.
      if(in(lawyr,2009,2023).and.in(lawst,2009,2013))
     &   call oldcounts(data,comnew,lawst)
c Like sstax, the ACTC payroll probe needs the original inputs.
c Count children before option 49. Both federal routines ignore
c the probe when option 49 removes them.
      if(in(lawyr,1998,2025).and.lawyr.ne.2021.and.
     &   nfedctc(data).ge.3)
     &   comnew(207) = -actcpayrate(data,lawyr,comnew)
c For law79, preserve the magnitudes behind totals already made
c by taxsim. Option 49 can hide a component but keep its total.
c Omit the components if the total itself is removed instead.
      if (in(lawyr,1977,1986)) then
         if (i.ne.11) comnew(166)=abs(data(85))+abs(data(86))
         if (i.ne.17) comnew(166)=comnew(166)
     &      +abs(data(17)-data(216))+abs(data(216))
c Option 89 folds state and rent into other property income.
         if (extnd(89).gt.0.d0.and.i.ne.79) then
            comnew(166)=comnew(166)+abs(data(211))+abs(data(212))
     &         +abs(data(79)-data(211)-data(212))
         endif
      endif
      if(i.gt.0) then                                                           
        datai = data(i)                                                         
        data(i) = 0.                                                            
      endif                                                                     
c Law60 and law79 can use the split instead of total dividends.
c Keep both parts excluded through the ACTC wage probe as well.
      if(i.eq.12) then
         divparts = data(176:177)
         data(176:177) = 0d0
      endif
c A joint earnings test must omit both parts of an excluded total.
      if(mstat.eq.2) then
         if(i.eq.11) then
            wageparts = data(85:86)
            data(85:86) = 0d0
         elseif(i.eq.17) then
            separt = data(216)
            data(216) = 0d0
         endif
      endif
      reprice=lawyr.eq.2020.and.data(4).eq.0d0.and.
     &        data(58).gt.0d0.and.data(91).gt.0d0
      if(reprice) initial=comnew
      if(lawyr.le.1976) then
          call law60(data,lawyr)
      elseif(lawyr.ge.1977.and.lawyr.le.1986) then 
          call law79(data,lawyr)
      elseif(in(lawyr,1987,2023)) then
          call law87(data,lawyr)
c Automatic elections (including prior-year returns) only know
c line 10b after comparing deductions. Repeat a standard return
c with that gift in benefits. Leave the preliminary UI test
c alone until tcalc requests the final election with -4.
          if(reprice.and.comnew(235).gt.0d0) then
             data(4)=-5d0
             comnew=initial
             call law87(data,lawyr)
          endif
      else
          call law24(data,lawyr)
      endif
c The probe below runs the federal law again with one more cent.
c North Carolina needs the child credit of the return itself.
      ctckept=ctcred
c Probe the ACTC under AMT, including its phase-in threshold.
c When option 49 removes combined wages, also probe the EIC
c slope even if it offsets all payroll tax and leaves no ACTC.
      if(lawyr.ge.1987) then
c Pub. 596 subtracts AMT even when there is no ACTC to probe.
          tableamt=in(lawyr,1998,2000).and.int(extnd(88)).eq.1
     &         .and.data(225).ge.2d0.and.comnew(70).gt.0d0
     &         .and.comnew(59).gt.0d0
          if(tableamt.or.(comnew(70).gt.0.and.comnew(143).eq.1.and.
     &        data(105).ne.1).or.(i.eq.11.and.comnew(118).ne.0)) then
             if(i.gt.0) data(i) = datai
             call actcamtrate(data,lawyr,i,tableamt)
             ctcred=ctckept
c State amounts below still need the option 49 omission.
             if(i.gt.0) data(i) = 0d0
          endif
      endif
      if(lawyr.lt.1987.or.lawyr.gt.2023) then
         comnew(245) = comnew(176)
         comnew(246) = comnew(53)
         comnew(247) = comnew(59)
      endif
      if(comnew(29).eq.0d0) comnew(100)=0.                                       
c Preserve federal amounts for states before restoring option 49.
c c(236) excludes the mortgage interest included in c(31).
c c(237) is portfolio income before dividends and gains.
c c(238) is net short-term gain. c(179) uses EITC rules.
      comnew(236)=max(0d0,comnew(31)-data(56))
      comnew(237)=data(14)+portprop(data,lawyr)
      comnew(238)=max(0d0,min(data(68),comnew(5)))
      if(reprice) data(4)=0d0
      if(i.gt.0) data(i) = datai
      if(i.eq.12) data(176:177) = divparts
      if(mstat.eq.2) then
         if(i.eq.11) data(85:86) = wageparts
         if(i.eq.17) data(216) = separt
      endif
      if(qss) data(2)=4d0
      return
      end                                                                       
