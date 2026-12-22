      subroutine watax(d,c,statax,law)
      parameter(last=2025,las=1)                                  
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
      logical in,eicok
      dimension wftca(0:3,2,2022:last),wftcm(0:3,2022:last)
      dimension std(2022:last)
      dimension wftce(6),iern(6)
      data iern/11,17,211,214,212,215/
      namelist/waeic/mst,ndep,pob,eicmax,por,poe,pos,exc,po,earncr
c exemption amount for capital gains tax
      data std/250000d0,262000d0,270000d0,278000d0/

c  from https://workingfamiliescredit.wa.gov/eligibility
c  first 4 items are for single, next 3 for joint this is the start of the phaseout
c  for 0,1,2, or 3 children.
      data wftca/
     2 16480d0,43492d0,49399d0,53057d0, 22610d0,49622d0,55529d0,59187d0,
     3 17640d0,46560d0,52918d0,56838d0, 24210d0,53120d0,59478d0,63398d0,
     4 18591d0,49084d0,55768d0,59899d0, 25511d0,56004d0,62688d0,66819d0,
     5 19104d0,50434d0,57310d0,61555d0, 26214d0,57554d0,64430d0,68675d0/
      data wftcm/
     2 300d0,600d0,900d0,1200d0,
     3 315d0,625d0,940d0,1255d0,
     4 325d0,640d0,965d0,1290d0,
     5 335d0,660d0,995d0,1330d0/

c https://revenue.iowa.gov/media/4099
      dimension pora(0:3,2022:last)
      data pora/
     2  .120,.120,.180,.240,   .126,.125,.188,.251,  
     4  .130,.128,.193,.258,   .134,.132,.199,.266/  

      taxbc=0 
      agi=c(2)
c WAC 458-20-285(4) requires federal EITC eligibility.
c https://github.com/PolicyEngine/policyengine-us/issues/7398
      earned=0
      ndep=min(int(d(225)),3)
      mst=int(d(7))
c The WFTC income limit (eicok below) must not skip the capital gains
c tax (RCW 82.87.040) or leave statax unset from the previous record.
c Federal EITC eligibility includes the 26 USC 32(i) investment income
c limit for the tax year (dy(law)); lim was never set.
c The WFTC table starts in 2022 and has no dependent column (mst=0).
      eicok=.false.
      agitol=childtol(d,c,law,.false.,0d0)
      fagi=cleanfagi(d,c)
      lawst=int(d(101))+int(extnd(79))
      lawf=lawst
      if(int(extnd(21)).gt.1) lawf=int(extnd(21))
      flate=1d0
      if(lawst.gt.last) flate=xndxa(lawf)/xndxa(last)
c In 2022 a separate filer needs a qualifying child and proof of
c separation, which TAXSIM lacks. WAC 458-20-285, answer 1A.
      if(law.ge.2022.and.in(mst,1,2).and.
     &   .not.(law.eq.2022.and.d(2).eq.6)) then
c Like the federal test, allow investment income at the limit.
         prop=c(179)-eicdiv()/flate
         eicok=anint(100d0*prop).le.100d0*dy(law).and.
     &         fagi-wftca(ndep,mst,law).lt.-agitol
      endif
      if(eicok) then
c Either spouse can satisfy the age test on a joint return.
c Signed joint earned income determines federal EITC eligibility.
         call eicage(law,d,eicf)
c Option 49 can leave one of these inputs out of federal earnings.
         wftce=(/d(11),d(17),d(211)/flate,d(214)/flate,
     &      d(212)/flate,d(215)/flate/)
         where(iern.eq.int(extnd(49))) wftce=0d0
         earned=sum(wftce)-.5d0*c(175)
c The federal EIC table starts at $1. Allow for cancellation in
c earnings (including the split wage step), preserving $.001 gaps
c even with large offsets. Only earnings enter this tolerance.
         scale=abs(d(85))+abs(d(86))+abs(d(17)-d(216)/flate)
     &        +(abs(d(216))+abs(d(211))+abs(d(212))+abs(d(214))
     &        +abs(d(215)))/flate+.5d0*abs(c(175))
         etol=min(.0005d0,64d0*epsilon(1d0)*scale)
         if(eicf.gt.0d0.and.d(105).eq.0d0.and.
     &      earned-1d0.ge.-etol) then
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
c WAC 458-20-285(4), 10C-D: AGI limits eligibility. The refund
c phases out on earned income.
            exc=max(0d0,earned-pos)
            po=exc*por
c DOR ETA 3240: reductions are rounded to the nearest dollar.
c Cents that cancel can leave an exact half dollar just below it.
            if(int(extnd(88)).eq.1) po=anint(po+etol*por)
            earncr=max(0d0,eicmax-po)
            if(int(extnd(30)).eq.148) write(*,wa48)
            if(fagi-poe.lt.-agitol) earncr=max(50d0,earncr)
c Federal eligibility also needs earnings below the limit
c (IRS Publication 596, Rule 15).
            if(earned-poe.ge.-etol) earncr=0d0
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
