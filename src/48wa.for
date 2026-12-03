      subroutine watax(d,c,statax,law)
      parameter(last=2026,las=2)                                  
c Personal income tax repealed in 1980 after the oil boom.                      
      implicit double precision (A-H,O-Z)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/wa48/mst,ndep,agi,eicmax,exc,pos,por,poe,po,
     & earncr,eicf,earned,taxinc,cgtax      
      dimension d(255),c(255)               
      logical in,okt,oks,eicok                            
      dimension wftca(0:3,2,2022:last),wftcm(0:3,2022:last)
      dimension std(2022:last)
      namelist/waeic/mst,ndep,pob,eicmax,por,poe,pos,exc,po,earncr
c exemption amount for capital gains tax
c 2026: WA DOR "Do you owe capital gains tax?", Updated Amounts table,
c Tax Year 2026 "Standard Deduction ... 290,000" (RCW 82.87.150)
      data std/250000d0,262000d0,270000d0,278000d0,290000d0/

c  from https://workingfamiliescredit.wa.gov/eligibility
c  first 4 items are for single, next 3 for joint this is the start of the phaseout
c  for 0,1,2, or 3 children.
      data wftca/
     2 16480d0,43492d0,49399d0,53057d0, 22610d0,49622d0,55529d0,59187d0,
     3 17640d0,46560d0,52918d0,56838d0, 24210d0,53120d0,59478d0,63398d0,
     4 18591d0,49084d0,55768d0,59899d0, 25511d0,56004d0,62688d0,66819d0,
     5 19104d0,50434d0,57310d0,61555d0, 26214d0,57554d0,64430d0,68675d0,
c 2026: the federal EITC completed phaseout amounts (Rev. Proc. 2025-32
c sec. 3.06(1)), as the 2022-2025 rows use the federal amounts
     6 19540d0,51593d0,58629d0,62974d0, 26820d0,58863d0,65899d0,70244d0/
      data wftcm/
     2 300d0,600d0,900d0,1200d0,
     3 315d0,625d0,940d0,1255d0,
     4 325d0,640d0,965d0,1290d0,
     5 335d0,660d0,995d0,1330d0,
c 2026: RCW 82.08.0206(3)(d) indexes the amounts by the Seattle CPI-W,
c rounded to $5; 2026 amounts are not yet published. Estimate: August
c 2025 / August 2024 CPI-W Seattle = 360.227/349.156 = 1.0317 (this
c ratio one year earlier reproduces the 2025 amounts)
     6 345d0,680d0,1025d0,1370d0/

c https://revenue.iowa.gov/media/4099
      dimension pora(0:3,2022:last)
      data pora/
     2  .120,.120,.180,.240,   .126,.125,.188,.251,  
     4  .130,.128,.193,.258,   .134,.132,.199,.266,
c 2026: maximum / phaseout range (2,500 or 5,000), as for 2025
     6  .138,.136,.205,.274/

      taxbc=0 
      agi=c(2)
c For wftc taxpayer must be eic eligible and have non-zero earnings
c https://github.com/PolicyEngine/policyengine-us/issues/7398
      earned=0
      ndep=min(numlt(19,d),3)
      mst=int(d(7))
c The WFTC income limit (eicok below) must not skip the capital gains
c tax (RCW 82.87.040) or leave statax unset from the previous record.
c Federal EITC eligibility includes the 26 USC 32(i) investment income
c limit for the tax year (dy(law)); lim was never set.
      eicok=c(179).lt.dy(law).and.agi.lt.wftca(ndep,mst,law)
      if(law.ge.2022.and.eicok) then
         call eicage(2022,d,eicf)
         okt=in(int(d(205)),25,64).or.d(8).gt.0.or.d(9).gt.0
         oks=in(int(d(206)),25,64).or.d(8).gt.0.or.d(9).gt.0
         if(okt) earned=c(205)
         if(oks) earned=earned+c(206)
         if(earned*eicf.gt.0d0.and.d(105).eq.0) then
            pob=5000
            eicmax=wftcm(ndep,law)
            poe=wftca(ndep,mst,law)
            if(ndep.eq.0) then 
               pos=poe-2500
               por=pora(0,law)
            else
               pos=poe-5000
               por=pora(ndep,law)
            endif
            exc=max(0d0,c(2)-pos)
            po=exc*por
            earncr=max(0d0,eicmax-po)
            if(int(extnd(30)).eq.148) write(*,wa48)
            if(c(2).lt.poe) earncr=max(50d0,earncr)
         endif
      else 
         earncr=0d0
      endif
c Capital Gains
      if(law.ge.2022) then
         taxinc=max(0d0,d(70)-std(law))
         cgtax=.07d0*taxinc
         if(law.ge.2025) then 
            cgtax=cgtax+.029d0*max(0d0,taxinc-1000000)
         endif
      else
         taxinc=0
         cgtax=0d0
      endif
      statax=cgtax
      statax=statax-earncr        
      taxbc=cgtax
      credit=earncr                                                       
      if(int(extnd(30)).eq.148) write(*,wa48)
      return                                                                    
      end                                                                       
