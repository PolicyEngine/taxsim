      integer function nmadep(d,law)
c MA Form 1 dependent deduction (line 13), then dependent and
c child and family credits (line 46). St. 1999 c.127 sec.69,
c 2021 c.24 sec.29 and 2023 c.50 secs.21-22.
c Disabled dependents can qualify too. TAXSIM has no such input.
      implicit none
      double precision d(255)
      integer law,ndeplt
      if(law.ge.2023) then
         nmadep=ndeplt(13,d)
      else
         nmadep=ndeplt(12,d)
      endif
c Only count known ages 65-114. With counts alone both terms
c return depx, so an unknown age is never treated as a senior.
      if(law.ge.2001) nmadep=nmadep+ndeplt(115,d)-ndeplt(65,d)
      if(law.le.2022) nmadep=min(2,nmadep)
      end

      subroutine mabiz(d,c,law,schedc,schede)
c Form 1 lines 6 and 7. Net both spouses' Schedule C profits
c and losses separately from Schedule E (DOR Directive 86-28).
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      logical etotal
      schedc=d(17)+d(211)+d(214)+d(212)+d(215)
      schede=c(8)
      etotal=d(101).ge.1987.and.extnd(86).gt.0
c MA recognizes S corporations from 1986 (830 CMR 62.17A.2).
c Federal c(8) includes them from 1987. Option 79 can shift
c the state year independently of the federal year d(101).
      if(.not.etotal.and.int(extnd(49)).ne.213) then
         if(law.ge.1986.and.d(101).lt.1987) schede=schede+d(213)
         if(law.lt.1986.and.d(101).ge.1987) schede=schede-d(213)
      endif
      end

      double precision function macare(d,c,law)
c Form 1 line 12 through 2020 and line 45 in 2021-22 use
c Form 2441 lines 4-5 with Massachusetts ages and expense caps.
c Include signed profits, even below the Schedule SE threshold.
c Alimony and S corporation income are not earnings.
      implicit none
      integer law,nfedcare
      double precision d(255),c(255),primary,spouse,cap
c Federal c(204) already limits expenses to Form 2441 earnings
c (law87). Its dollar caps exceed MA's $240/$480. In 2021 MA
c can count a child excluded by the federal relative-age test.
      if(law.eq.2022.or.(law.eq.2021.and.nfedcare(d).gt.0)) then
         macare=c(204)
         return
      endif
      primary=d(85)+d(17)-d(216)+d(211)+d(212)
      spouse=d(86)+d(216)+d(214)+d(215)
c sstax supplies each spouse's SE tax and, for the payroll tax
c holiday, the special deduction from Schedule SE line 13, c(214).
      if(law.ge.1990.and.c(214).gt.0d0) then
         primary=primary-c(251)
         spouse=spouse-c(252)
      else if(law.ge.1990) then
         primary=primary-.5d0*c(209)
         spouse=spouse-.5d0*c(210)
      endif
      cap=primary+spouse
      if(d(2).eq.2) cap=min(primary,spouse)
      macare=max(0d0,min(d(64),cap))
      end

c The deduction for self-employment tax that federal AGI took. Read
c it before the state calls sstax, which replaces c(175) and c(214).
      double precision function fedsed(d,c)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      logical in
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      iyr=int(d(101))
      fedsed=0d0
      if(iyr.lt.1990) return
c Schedule SE line 13 during the payroll tax holiday.
      if(in(iyr,2011,2012)) then
         fedsed=c(214)
      elseif(int(extnd(87)).gt.0.and.iyr.le.2023) then
c With option 87 law87 takes half of d(43) instead.
         fedsed=.5d0*d(43)
      else
         fedsed=.5d0*c(175)
      endif
      end

      double precision function cbgain(d)
c The gains of Schedule CB, which counts them without any losses:
c short-term gains on one line and long-term gains on another. So
c the loss of one kind doesn't lower the gain of the other.
      implicit double precision(a-h,o-z)
      dimension d(255)
      common /psubr/ dummy(13),extnd(0:100)
      cbgain=0d0
      if(int(extnd(49)).ne.68) cbgain=max(0d0,d(68))
      if(int(extnd(49)).ne.70) cbgain=cbgain+max(0d0,d(70))
      end

      double precision function cbloss(d,c,law)
c What to add to federal income for Schedule CB: the losses in c(6),
c and for a federal year before 1987 (option 79) what it left out of
c gains and dividends and took off for two earners. Massachusetts
c has the federal limit on business losses from 2022. For earlier
c years take off what that limit added, c(226). With option 79 a
c later year takes this law year's limit. Federal 1981 excluded
c interest and dividends together, all in c(4).
      implicit double precision(a-h,o-z)
      integer law
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      cbloss=cbgain(d)-c(6)
      if(abs(cbloss).lt.1d-6) cbloss=0d0
      if(law.le.2021) then
         cbloss=cbloss-c(226)
      elseif(int(d(101)).ne.law.and.int(extnd(79)).ne.0) then
         cbloss=cbloss+cblimit(d,c,law)
      endif
      if(int(d(101)).ge.1987) return
      cbloss=cbloss+c(32)
      div=0d0
      if(int(extnd(49)).ne.12) div=d(12)
      if(int(d(101)).eq.1981.and.int(extnd(49)).ne.14) div=div+d(14)
      cbloss=cbloss+max(0d0,div-c(4))
      end

      double precision function cblimit(d,c,law)
c What this law year's limit on business losses adds beyond c(226).
      implicit double precision(a-h,o-z)
      integer law
      dimension d(255),c(255),q(255)
      common /psubr/ dummy(13),extnd(0:100)
      q=d
      i49=int(extnd(49))
      if(i49.gt.0.and.i49.le.255) q(i49)=0d0
      prop=portprop(d,law)
      if(i49.eq.79) prop=0d0
      busnet=sum(q(74:79))+q(213)+max(0d0,q(73))
      if(int(d(101)).ge.1987.and.extnd(86).gt.0d0) busnet=q(142)
      busnet=busnet+q(17)+q(211)+q(212)+q(214)+q(215)-prop
      cblimit=max(0d0,eblf(law,d)-busnet)-c(226)
      end

      double precision function cbdiv(d,c)
c The dividends in that income, without TAXSIM's own $.001.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      cbdiv=c(4)
      if(int(d(101)).lt.1987) then
         cbdiv=0d0
         if(int(extnd(49)).ne.12) cbdiv=d(12)
      endif
      cbdiv=max(0d0,cbdiv-agimill(int(d(101)))/stflate(d))
      end

      double precision function macbinc(d,seded,closs,base)
c G.L. c. 62, secs. 6(k)(1) and 2(d)(1)(K). Undo the deduction
c in federal AGI, using the federal year even with option 79.
c Section 6(k)(1) also adds back capital losses, closs.
      implicit double precision(a-h,o-z)
      dimension d(255)
      macbinc=max(0d0,base)
      if(seded.eq.0d0.and.closs.eq.0d0) return
c Remove the dividend marker before rounding the restored income.
      amount=base+seded+closs-agimill(int(d(101)))/stflate(d)
      macbinc=max(0d0,wcent(amount,d))
      end

      double precision function macbcr(d,c,law,top,cap,seded,
     &   closs,hy,ex)
c Schedule CB floors ordinary income before adding benefits,
c transfers, dividends and gains. Option 49 omits a payment
c from both the worksheet and the old comparison income.
      implicit double precision(a-h,o-z)
      integer law
      double precision macbline,income
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      common/data51/d51
      common/mtrstep/fdiff,mtr
      logical, save :: dividend=.false.,repair=.false.
      i49=int(extnd(49))
      income=hy
      if(i49.eq.91) income=c(2)-c(79)+d(41)
      if(i49.eq.41) income=c(2)+d(91)-c(79)
c Schedule CB doesn't take off the $300 for gifts that federal AGI
c of 2020 leaves out (Form 1040, line 10b).
      income=income+c(235)
      was=income+d(41)-ex
      if(i49.eq.41) was=income-ex
c Section 6(k)(1) includes unemployment excluded federally as
c "gross receipts from any other source".
      uiout=0d0
      if(i49.ne.82) uiout=max(0d0,d(82)-c(78))
      ordinary=c(2)+c(235)-c(79)+uiout+seded+closs
     &   -agimill(int(d(101)))/stflate(d)-cbgain(d)-cbdiv(d,c)
      prop=0d0
      if(i49.ne.79) prop=portprop(d,law)
      base=income+uiout
c Royalties absorb losses. Dividends sit outside the floor.
c On the base pass choose the credit closer to the old one,
c keeping royalties on a tie. Reuse that reading for the step.
      if(fdiff.eq.0d0) then
         dividend=.false.
         repair=(prop.gt.0d0.and.ordinary-prop.lt.-.005d0)
     &      .or.(i49.eq.41.and.d(41).ne.0d0)
     &      .or.(i49.eq.91.and.d(91).ne.0d0)
      endif
      if(.not.dividend) then
         below=min(0d0,ordinary)
         macbcr=macbline(d,top,cap,seded,closs,base-below-ex,
     &      below,was,1,repair)
         if(fdiff.ne.0d0.or.prop.le.0d0.or.
     &      ordinary-prop.ge.-.005d0) return
      endif
      below=min(0d0,ordinary-prop)
      alt=macbline(d,top,cap,seded,closs,base-below-ex,
     &   below,was,2,repair)
      if(fdiff.eq.0d0) then
         old=0d0
         if(was.le.top) old=min(cap,max(0d0,
     &      max(d51,.25d0*d(160))-.1d0*max(0d0,was)))
         dividend=abs(alt-old).lt.abs(macbcr-old)
      endif
      if(dividend) macbcr=alt
      end

      double precision function macbline(d,top,cap,seded,closs,
     &   base,below,was,k,repair)
c The circuit breaker credit. Massachusetts has had a whole-dollar
c method for its forms since 1956 (830 CMR 62C.4.1), and booklets
c from 2016 on require it. So up to 49 cents over the income limit
c don't end the credit. By default the credit itself follows the
c cents, as before. Within those 49 cents it stays what it is at the
c limit, so another cent costs nothing there. If whole dollars leave
c no credit there, it is zero as before. Option 88 takes whole
c dollars on each line of Schedule CB. A marginal step doesn't end a
c credit of less than half a dollar, which the form never shows.
c below is what a loss took the 5% income of Form 1 under zero. Then
c only dividends, gains, benefits and transfers are left.
c Form 1 rounds its own lines first. If that and rounding the total
c fall on different sides of the limit, the older test stays, on the
c older income, was. The marginal run then follows the first run,
c unless only the added cent brings the two apart and the older
c test ends the credit there too.
      implicit double precision(a-h,o-z)
      double precision macbinc
      dimension d(255)
      integer item(18)
      logical within,unsure,repair
      logical, save :: within0(2)=.false.,unsure0(2)=.false.
      logical, save :: was0(2)=.false.
      logical, save :: over0(2)=.true.
      common/data51/d51
      common/mtrstep/fdiff,mtr
      common /psubr/ dummy(13),extnd(0:100)
      data item/11,14,20,21,41,68,70,72,79,82,91,211,212,213,214,215,
     &   216,17/
      i88=int(extnd(88))
      count=macbinc(d,seded,closs,base)
      whole=max(0d0,wdollar(base+seded+closs
     &   -agimill(int(d(101)))/stflate(d),d))
      macbline=0d0
      total=base+seded+closs
      amount=total-agimill(int(d(101)))/stflate(d)
      forms=amount
      do i=1,18
         if(below.lt.0d0.and.item(i).ne.41.and.item(i).ne.91.and.
     &      item(i).ne.68.and.item(i).ne.70) cycle
c What option 49 leaves out of federal income isn't on a line.
         if(item(i).eq.int(extnd(49))) cycle
         if(item(i).eq.216.and.int(extnd(49)).eq.17) cycle
         x=d(item(i))
         if(item(i).eq.17) x=x-d(216)
c A capital loss adds nothing to total income.
         if(item(i).eq.68.or.item(i).eq.70) x=max(0d0,x)
c Half a dollar rounds up, for a loss too.
         forms=forms+sign(wdollar(abs(x),d),x)-x
      enddo
      x=d(12)-.001d0/stflate(d)
      if(int(extnd(49)).eq.12) x=0d0
      forms=forms+wdollar(x,d)-x
      within=whole.le.top
      unsure=within.neqv.wdollar(forms,d).le.top
c In the repaired cases compare the rounded total once. Do not
c fall back to the old income when individual lines round apart.
      if(repair) then
         unsure=.false.
         count=max(0d0,amount)
         forms=count
      endif
      if(unsure) within=was.le.top
      if(fdiff.eq.0d0) then
         within0(k)=within
         unsure0(k)=unsure
         was0(k)=was.le.top
         over0(k)=.not.within.or.count.gt.top
c At the limit suppress cents the printed credit never shows.
         if(repair) over0(k)=wcent(count,d).ge.top
      elseif(unsure0(k).or.(unsure.and..not.was0(k))) then
         within=within0(k)
      endif
      if(.not.within) return
      count=min(count,top)
c Schedule CB uses real estate tax paid on the principal home.
      ptax=max(d51,.25d0*d(160))
      macbline=max(0d0,ptax-.1d0*count)
      if(i88.ne.0) whole=max(0d0,wdollar(forms,d))
      printed=max(0d0,
     &   max(wdollar(d51,d),wdollar(.25d0*wdollar(d(160),d),d))
     &   -wdollar(.1d0*min(whole,top),d))
      if(i88.ne.0) then
         macbline=printed
      elseif(over0(k).and.printed.lt..5d0/stflate(d)) then
         macbline=0d0
      endif
      macbline=min(cap,macbline)
      end

      subroutine matax77(d,c,statax,law) 
c 2024 guessed at xmps,xhpd,xmpo,sec,xmplim,surtax,gnx,sslim,eicr,tab89,add,txph                                 
c nts,hymax*,
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      double precision macbcr,fedsed
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/times/zitem,ptax,txrate,h                                          
      common/xcom/xa(55)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      namelist/ma22/bded,excxmp,excxmpd,excxmps,taxinc,divcap,
     & xl19,xl21,xl22,xl23,xl24,xl25,xl26,xl27,xl28,
     & xl29,xl30,xl31,dxl13,dxl14,dxl15,xl32,xl33,xl35,wxl1,
     & wxl2,wxl3,wxl4,wxl5,dxl16,dxl17,dxl18,dxl19,dxl20,
     & dxl21,wdxl1,wdxl2,wdxl3,wdxl4,wdxl5,wdxl6,xl34,
     & xl36,xl37,xl38,xl39,cinc,cinc1,statax,ainc,ainc1,
     & tbinc1,tbinc2,tbinc3,exemp,b1inc,b2inc,binc,
     & statxa,statxb,statxc,taxbin,rnt
      dimension d(255), c(255)                                          
      integer s, sep                                                            
      logical in,netbiz,maroom,giftb
      double precision left
      double precision macare
      double precision blind, bus, ch, fica, rnt, scred, ntscr                  
      double precision ntsr, licrr,loss1,loss2                                  
      dimension xmps(1977:last),xmplim(1977:last),surtax(1977:last)             
      dimension sec(1977:last),xmpd(1977:last), xmpo(1977:last)                 
      dimension gnx(1977:last),sslim(1977:last),eicr(1997:last)                 
      dimension tab89(1977:last),add(1995:last),txph(1994:last)                 
      double precision nts(1977:last,2),                                        
     &licrh(1995:last),licrm(1995:last)                                         
      dimension uithrs(2020:2024)
c 2001+ Curcuit Breaker Credit d9>0, sep=1                                      
c cbmax,hymaxs,hymaxh,,hymaxm will have actual amounts for 2021-2023            
c 2005: TIR 05-17, 840 and 45000, 56000, 67000.
      dimension cbmax(2001:last),                                               
     & hymaxs(2001:last),hymaxh(2001:last),hymaxm(2001:last)                    
      dimension ctca(2021:last)
      dimension stthres(2023:last)

      data stthres/1000000d0,1053750d0,1083150d0/
      data ctca/240,240,310d0,440d0,las*440d0/
      data cbmax/385.d0, 790.d0, 810.d0, 820.d0, 840.d0, 870.d0, 900.d0,        
     &           930.d0, 960.d0, 970.d0, 980.d0,1000.d0,1030.d0,1050.d0,        
     &         2*1070.d0,1080.d0,1100.d0,1130.d0,1150.d0,1170.d0,               
     2         1200.d0,2590d0,2729d0,2820d0/                                                       
c do not forget to change cbmax,hymax(s),(m),(h) for years 2022 and 23          
      data uithrs/5*10200.d0/                                                   
c hymax[shm] from Schedule CB                                                                               
      data hymaxs/41000.d0,42000.d0,43000.d0,44000.d0,45000.d0,                 
     &   46000.d0,48000.d0,49000.d0,2*51000.d0,52000.d0,                        
     &   53000.d0,55000.d0,56000.d0,3*57000.d0,                                 
     8   58000.d0,60000.d0,61000.d0,62000.d0,64000d0,69000d0,
     4   72000d0,75000d0/                                 
      data hymaxh/51000.d0,53000.d0,54000.d0,55000.d0,56000.d0,                 
     &   58000.d0,60000.d0,62000.d0,2*64000.d0,65000.d0,                        
     &   67000.d0,69000.d0,70000.d0,2*71000.d0,72000.d0,                        
     8   73000.d0,75000.d0,76000.d0,78000.d0,80000d0,86000d0,
     4   91000d0,las*94000d0/                                 
      data hymaxm/61000.d0,63000.d0,64000.d0,66000.d0,67000.d0,                 
     &   70000.d0,72000.d0,74000.d0,2*77000.d0,78000.d0,                        
     &   80000.d0,82000.d0,84000.d0,85000.d0,2*86000.d0,                        
     8   88000.d0,90000.d0,92000.d0,93000.d0,96000d0,103000d0,
     4  109000d0,112000d0/
c                                                                               
      data eicr/4*.1d0,15*.15d0,3*.23d0,4*.3d0,2*.4d0,las*.4d0/                                 
      data txph/2*3400.0d0,4520.0d0,4065.0d0,7385.0d0,3*6800.0d0,               
     & 3*5100.0d0,5525.0d0,5950.0d0,6375.0d0,17*6800.0d0,
     5 las*6800d0/                       
c The credit ends at 1.75 times nts (plus add for couples).
      data licrh/19250.0d0,21210.0d0,20413.75d0,26223.75d0,
     & 3*25200.0d0,3*22225.0d0,22968.75d0,23712.5d0,24456.25d0,
     & 17*25200.0d0,las*25200d0/                                                            
      data add/1000.0d0,1330.0d0,1195.0d0,2175.0d0,3*2000.0d0,                  
     & 3*1500.0d0,1625.0d0,1750.0d0,1875.0d0,17*2000.0d0,
     5 las*2000d0/              
      data licrm/21000.0d0,23537.5d0,22505.0d0,30030.0d0,
     & 3*28700.0d0,3*24850.0d0,25812.5d0,26775.0d0,27737.5d0,
     & 17*28700.0d0,las*28700d0/
      data xmps/5*2000.d0,14*2200.d0,2925.d0,2630.d0,4780.d0,                   
     & 3*4400.d0,3*3300.d0,3575.d0,3850.d0,4125.d0,17*4400.d0,
     5 las*4400d0/                  
      data xmpd/600.0d0, 9*700.0d0,38*1000.0d0,las*1000d0/                                 
      data xmpo/600.0d0, 47*700.0d0,las*700d0/                                            
      data sec/600.0d0,700.0d0,3*800.0d0,5*1000.0d0,38*0.0d0,
     & las*0d0/                   
      data xmplim/4400.0d0, 4500.0d0, 3*4600.0d0, 4800.0d0,                     
     & 13*4400.0d0,5850.0d0,5260.0d0,                                           
     &            9560.0d0,3*8800.0d0,3*6600.0d0,7150.0d0,                      
     & 7700.0d0,8250.0d0,17*8800.0d0,las*8800d0/                                           
      data surtax/9*1.0750d0,39*1.0d0,las*1d0/                                          
      data gnx/3*0.0d0, .20d0, .40d0, .60d0, 14*.50d0,28*0.0d0,
     & las*0d0/                 
      data sslim/5*1.e20, 2170.80d0, 42*2000.0d0,las*2000d0/                               
      data nts/                                                                 
     s  7*3000.0d0, 3600.0d0, 4400.0d0,  6000.0d0, 38*8000.0d0,
     5  8000d0,                 
     m  7*5000.0d0, 6100.0d0, 7200.0d0, 10000.0d0, 8*12000.0d0,
     m 11000.0d0,12120.0d0,11665.0d0,14985.0d0,3*14400.0d0,
     m 3*12700.0d0,13125.0d0,13550.0d0,13975.0d0,17*14400.0d0,
     5 14400d0/                  
      data tab89/ 12*.05d0, .05375d0,.0595d0,.0625d0,8*.0595d0,                 
     & .0585d0,0.056d0,10*.053d0,2*.0525d0,.052d0, .0515d0,3*.051d0,            
     & .0505d0,5*.05d0,.05d0/                                                         
c   condition for receiving extra exemptions                                    
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      blind=0.                                                                  
      bus=0.                                                                    
      ch=0.                                                                     
      ctc=0
      fica=0.                                                                   
      ntscr=0.                                                                  
      rnt=0.                                                                    
      scred=0.                                                                  
      s=0                                                                       
      txcr=0.                                                                   
      rt=0.                                                                     
c  'x' is  marital status binary variable                                       
      x=0.                                                                      
      hy=c(2)+d(91)-c(79)+d(41)
      if(law.le.1984.and.mst.eq.2)x=1.                                          
      if(law.ge.1985.and.(mst.ne.3.or.mst.ne.6))x=1.                            
c Exemptions                                                                    
      txp=xmps(law) 
c Separate filers got half the single amount (1979 c. 409 s. 3,
c 1982 c. 377 s. 1) until 1987 (1986 c. 488 s. 31).
      if(sep.eq.2.and.in(law,1979,1986)) txp=.5d0*txp
      if(mst.eq.2) then                                                         
        if(law.le.1986) then                                                    
c G.L. c. 62, sec. 3B(b)(2)(A) includes self-employment
c in the lower earner's income (Elwood, 369 Mass. 193 n.8).
          spy=careearn(d)
          txp=txp+(spy+sec(law))                                                
          txp=min(txp,xmplim(law))                                              
        else                                                                    
          txp=min(d(7)*xmps(law),xmplim(law))                                
        endif                                                                   
      endif       
      if(law.ge.1994) then                                                      
         if(mst.eq.4.or.mst.eq.7) txp=txph(law)                                 
      endif     
      edical=c(20)                                                         
      edxmp = edical*x                                                          
c Blind and Dependent Exemptions                                                
      blind=d(10)*2200.                                                      
      ageex = d(9)*xmpo(law)                                                 
      depex = d(8)*xmpd(law)                                                 
      exemp=(d(8)*xmpd(law))+(d(9)*xmpo(law))+txp+edxmp+blind             

c Income part MA Form 1                                                         
c  calculate B INCOME; taxed at approximately 5%                                
c  uses federal agi definitions (w/adjustments) from previous years             
c TIR 23-5. No section 461(l) cap through 2021.
      call mabiz(d,c,law,schedc,schede)
      b1inc=d(11)+schedc+d(21)
      b2inc=d(72)+d(24)+d(23)+d(20)+d(19)                       
c Massachusetts never took the federal exclusions of 2009 and 2020
c (TIR 09-21), which c(78) can still hold with option 79. Count all
c unemployment pay, as in the same years without it.
      ui=c(78)
      if(in(law,1987,1995).and.int(extnd(49)).ne.82) ui=d(82)
      if(law.le.1989) then
        if(in(law,1986,1987)) schede=schede-d(72)
        b1inc=b1inc+schede
        if(law.ge.1982) b2inc=b2inc+ui
        binc=b1inc+b2inc
      else
c Its own rule for 2020 and 2021 is below.
        if(law.eq.2009.or.(in(law,1999,2019).and.
     &     int(extnd(49)).ne.82)) ui=d(82)
        binc=b1inc+b2inc+schede+ui
        if(in(law,2020,2021).and.d(82).gt.0) then         
c MA St. 2021 c. 9: up to $10,200 per recipient at or below
c twice the poverty guideline. povertf counts additional people.
c The worksheet for 2021 has the limits of 2020 too ($25,520 for
c one person): 2021 Form 1 instructions, Schedule Y, line 9c.
           nsize = 1                                                            
           if(mst.eq.2) nsize = 2                                               
           nsize = nsize + int(d(8))                                         
           ulevel = 2*povertf(2020,nsize-1)
           hyun = c(2)+d(91)-c(79)+d(82)-c(78)
c Omit the artificial dividend. Compare income in whole cents, or
c with option 88 in whole dollars, as on the form.
           hyun=hyun-agimill(int(d(101)))
           if(int(extnd(88)).eq.1) then
              hyun=wdollar(hyun,d)
           else
              hyun=wcent(hyun,d)
           endif
           unded = 0.d0                                                         
           if(hyun.le.ulevel) then                                              
             unded = min(d(82)-d(180),uithrs(law))+                       
     &               min(d(180),uithrs(law))                                 
           endif                            
           binc = binc + d(82) - c(78) - unded                          
        endif                                                                   
      endif
c Form 1 bank interest and its AGI addback use the same limit.
c https://malegislature.gov/Bills/192/HD4526.pdf#page=38
      if(law.ge.1999) then
        bnkintded=100d0*max(1d0,d(7))
        binc=binc+max(0d0,d(14)-bnkintded)
      else
c Through 1998 TAXSIM taxes d(14) in Part A. Keep its AGI rule.
        bnkintded=100d0*d(7)
      endif
c Deductions part MA Form 1                                                    
c Amount paid to Soc. Sec , Medicare
      sedagi=fedsed(d,c)
      closs=cbloss(d,c,law)
c With option 79 the tax withheld is the federal year's.
      lawss=law
      if(law.le.1995.or.law.ge.1999) lawss=int(d(101))
      call sstax(d,c,lawss)
      fica=min(2000d0,c(183))+min(2000d0,c(184))
      ch = 0.d0                                                                 
      ch1 = 0.d0                                                                
c Form 1 line 13. Line 12 is an alternative, with its own ages.
      ndep = nmadep(d,law)
      if(ndep.gt.0.and.sep.eq.1) then
          if(law.le.1996) ch=600.                                               
          if(law.ge.1997.and.law.le.2000) ch=1200.                              
          if(law.eq.2001) ch=2400.*ndep
          if(in(law,2002,2020)) ch=3600.*ndep
      endif
c TIR 90-4 and 98-8. MA kept the under-15 test through 1997.
c Counts alone cannot identify ages 13-14. Keep the dep13 proxy.
      ncare = ndepcare(d)
      if(agevars.and.law.le.1997) ncare = ndeplt(15,d)
      if(ncare.gt.0.and.sep.eq.1.and.law.le.2020) then
c St. 1977 c.599 sec.6, LR 83-76 and TIR 99-19 item 6.
          if(law.le.1982) then
            carelim = 2000.d0
          elseif(law.le.2000) then
            carelim = 2400.d0
          elseif(law.eq.2001) then
            carelim = 3600.d0
          else
            carelim = 4800.d0
          endif
          ch1 = min(macare(d,c,law),carelim*min(2,ncare))
          ch = max(ch,ch1)                                                      
      endif                                                                     
c  50% rental deduction                                                         
      if(law.eq.1981) then 
         rnt = d(160)*.5                                        
      elseif(in(law,1982,1996)) then
         rnt = min(d(160)*.5,2500.0d0)                          
      elseif(in(law,1997,2001)) then
         rnt = min(d(160)*.5,2500.0d0)                          
         if(mst.eq.3.or.mst.eq.6) then                
            rnt=min(d(160)*.5,1250.0d0)                                           
         endif
      elseif(in(law,2002,2022))  then 
         rnt=min(d(160)*.5,3000.d0/sep)                       
      elseif(law.ge.2023) then 
         rnt=min(d(160)*.5,4000.d0/sep) 
      endif
c provision actually starts earlier;TAXSIM var does not until 1982              
      if(law.ge.1982)bus=d(27)                                               
      bded=fica+ch+bus+d(26)+d(30)+d(62)
c deductions are allowed against 5% income only
c Keep the 1978 combined floor, including all of Schedule C.
      netbiz=law.eq.1977.or.in(law,1979,1986)
      earned=c(37)
      if(law.eq.1978) earned=max(0d0,d(11)+schedc+d(21))
      bdedlim=earned+d(14)+d(20)+d(72)
      if(netbiz) bdedlim=bdedlim+max(0.d0,d(21))
c Section 3(B)(a) takes these off all Part B income (LR 79-18).
      if(law.le.1995.or.in(law,1999,2020))
     &   bdedlim=max(bdedlim,binc)
c In the other years, with rent, up to the income that is surely
c Part B: not otherprop, which can hold dividends, nor interest.
      sure=-1d99
c In 1996-98 dividends had a rate of 12 percent, so a return with
c positive otherprop keeps the narrower limit. So does one with
c interest. TAXSIM taxes it as another state's bank's, and with one
c in Massachusetts a loss couldn't cancel it.
      if(in(law,1996,1998)) then
         if(maroom(portprop(d,law).le.0d0.and.d(14).le.0d0))
     &      sure=binc
      endif
      if(law.ge.2021)
     &   sure=surema(d,binc,bnkintded,bded+rnt,exemp,law,
     &               min(bded,bdedlim)+rnt)
c 830 CMR 62.3.1. Rent can offset all Part B income,
c including Schedule E profits. The floor below keeps it in B.
      bded=max(min(bded,bdedlim)+rnt,min(bded+rnt,sure))
c Income after deductions                                                       
      tbinc1 = max(0.d0,binc - bded)
c St. 2001 c. 136: gifts within the limits of section 170 lower
c Part B income before exemptions, even when the federal return
c takes the standard deduction. They lower no other income.
c Another federal year can allow more than the 50 percent of 2001,
c and those of 2009 and 2020 can leave out unemployment pay.
c Option 49 can give c(23) limits that don't fit this income. Those
c returns keep the older order below.
      gift01=0d0
      giftb=law.eq.2001.and.
     &      (int(extnd(49)).eq.0.or.int(extnd(49)).eq.50)
      if(giftb) gift01=min(tbinc1,c(23))
      if(giftb.and.int(d(101)).ne.2001)
     &   gift01=min(gift01,.5d0*max(0d0,c(2)+ui-c(78)))
c Income after exemptions                                                       
      tbinc2 = max(0.d0,tbinc1 - gift01 - exemp)
c   calculate A INCOME; taxed at 10%; after 1990 taxed at 12%                   
      gainc=0d0
      if(law.le.1995) then
        cg = 0.                                                                 
c   calculc cap gain using massachusetts exclusion,limit loss carryforward      
        cfd = 0.                                                                
        ccg = d(67)+d(69)                                                 
c   carryovers already included in gains figures                                
c LR 80-84. Take the deduction after a short-term loss.
        if(law.le.1982) cg=d(68)+d(70)+ccg
     &    -gnx(law)*max(0d0,min(d(70),d(68)+d(70)))
        if(law.ge.1983)cg = d(70)+d(68)                                   
     &    -max((d(70)+d(68))*gnx(law),0.0d0)+ccg                          
        if(ccg.le.cg) then                                                      
          cg = cg-ccg                                                           
          cfd = 0.                                                              
        else                                                                    
          cfd = min(1000.0d0,ccg-cg)                                            
          cg = max(0.0d0,cg-ccg)                                                
        endif                                                                   
c Leave out TAXSIM's .001 dividend before flooring the balance.
        divint=d(12)+d(14)-cfd
        if(.not.ispuf) divint=divint-.001d0
        divint=max(0d0,divint)
        if(law.le.1982) then
          ainc=cg+divint
        else
c Only a net long-term gain is halved (1983 c. 233 s. 14).
          ainc=max(0d0,d(68)+d(70))
     &      -.5d0*max(0d0,min(d(70),d(68)+d(70)))+divint
        endif
      else if(law.le.1998) then
c 1999 c. 127 ss. 64, 376. A short-term loss comes off interest and
c dividends, then off long-term gains. A long-term loss comes off
c short-term gains, then off the rest of interest and dividends.
c Long-term gains, gainc, are taxed apart from 1996 (1994 c. 195).
c Without TAXSIM's .001 dividend, which can tip the cent. It is in
c d(12) here even when option 49 leaves dividends out federally.
        divint=d(12)+d(14)
        if(.not.ispuf) divint=divint-.001d0
        gain=d(70)+d(18)
        sloss=max(0d0,-d(68))
        closs=max(0d0,-gain)
        gainc=max(0d0,gain-max(0d0,sloss-divint))
        ainc=max(0d0,divint-sloss-max(0d0,closs-max(0d0,d(68))))
     &    +max(0d0,d(68)-closs)
      else                                                                      
        ainc = 0.                                                               
        if(d(68).gt.0.d0) ainc = d(68)                                    
      endif
      ainc1 = ainc
      exded = 0.                                                                
      exdedc = 0.                                                               
      bagi=0.                            
      exded=-1                                              
c Specific order in which deductions/exemptions must be taken                   
      if(law.le.1989) then                                                      
       loss1=0.                                                                 
       loss2=0.                                                                 
       if(b1inc.lt.0.)loss1=b1inc                                               
       if(b2inc.lt.0.)loss2=b2inc                                               
       if(law.le.1988) then                                                     
c Part B AGI precedes section 3B deductions and exemptions
c (DOR Directive 86-27). A net loss leaves zero Part B AGI.
         bagi=max(0.d0,binc)
         binc=max(0.0d0,binc-bded)                                              
         xtra=max(0.0d0,exemp-binc)                                             
         binc=max(0.0d0,binc-exemp)                                             
c Directive 86-39. Separate filers keep exemptions in Part B.
c LR 80-50 and Directive 86-27 allow the rest to use the excess.
         if(sep.eq.1) ainc=max(0d0,ainc-xtra)
       else if(law.eq.1989) then                                                
c  calculate 5.375% taxable income                                              
         b1inc=max(0.0d0,b1inc+loss2)                                           
         xded=max(0.0d0,min(bded,bded-b1inc))                                   
         b1inc=max(0.0d0,b1inc-bded)                                            
         xex=max(0.0d0,exemp-b1inc)                                             
         b1inc=max(0.0d0,b1inc-exemp)                                           
c  calculate 5% taxable income                                                  
         b2inc=max(0.0d0,b2inc+loss1)                                           
         b2inc=max(0.0d0,b2inc-xded)                                            
         xex2=max(0.0d0,xex-b2inc)                                              
         b2inc=max(0.0d0,b2inc-xex)                                             
         if(sep.eq.1) ainc=max(0d0,ainc-xex2)
       endif                                                                    
      else if(law.ge.1990.and.law.le.1998) then                                 
c LR 80-50. A Part B loss cannot increase unused exemptions.
        bagi = tbinc1
        if(bagi.lt.exemp.and.sep.eq.1) then                                     
           exded = exemp - bagi                                                 
c What interest, dividends and short-term gains don't use comes off
c long-term gains (1994 c. 195 s. 19).
           gainc=max(0d0,gainc-max(0d0,exded-ainc))
           ainc=max(0.0d0,ainc-exded)                                           
        endif                                                                   
      endif
c Interest(other than MA State) and Dividend income (MA Sch B)                  
c Applicable to tax years beginning on or after January 1,1999,                 
c the tax rate on dividends and interst (other than interst from                
c Massachusetts banks) is LOWERED from 12% to 5.95%                             
      binc1 = 0.d0                                                              
      tbinc3 = 0.d0                                                             
      divrec = max(d(12),d(176)+d(177))                                
c Leave out TAXSIM's .001 dividend before losses use any of it.
      if(law.ge.1999.and..not.ispuf) divrec=divrec-.001d0
        excxmp =0.d0                                                             
        excxmpd=0.d0
        excxmps=0.d0
        excxmpl=0.d0
      if(law.ge.1999) then                                                      
c St. 2002 c. 364 ss. 4, 21 limits combined losses against
c dividends. Before 2002 only the dividends limit the offset.
        divcap=divrec
        if(law.ge.2002) divcap=min(divrec,2000d0)
c G.L. c. 62, sec. 3(A)(b) and (C)(b). Separate filers cannot
c use excess exemptions on Schedule B or Schedule D line 20.
        if(binc-bded-gift01.lt.exemp.and.sep.eq.1)
     &     excxmp=exemp-max(0d0,binc-bded-gift01)
        if(excxmp.gt.0.d0) then 
           excxmpd=min(excxmp,divrec)
           excxmp=max(0.d0,excxmp-excxmpd)
        endif
c Excess exemptions for STCG income
        if(excxmp.gt.0.d0) then 
           excxmps=min(excxmp,max(0.d0,ainc))
           excxmp=excxmp-excxmps
        endif                                                                   
c Excess exemptions for LTCG income                                             
        if(excxmp.gt.0.d0) then
           excxmpl=excxmp
        endif
c Part 1 of MA Schedule B                                                       
        xl9 = divrec
c Schedule B through line 31                                                    
        xl19 = d(68)                                                         
        xl20 = 0.d0                                                             
        xl21 = 0.d0                                                             
        xl22 = 0.d0                                                             
        xl23 = 0.d0                                                             
c guess
        wdxl5=0d0
        if(d(68).lt.0.d0) then                                               
c Taxpayer has dividends&capital loss                                           
          xl20 = min(divcap,abs(d(68)))
          xl21 = d(68) + xl20                                                
          if(xl21.lt.0.d0.and.d(70).gt.0.d0)                                 
     &    xl22 = min(abs(xl21),d(70))                                        
          xl23 = xl21 + xl22                                                    
        endif                                                                   
        xl24 = max(0.d0,xl19)                                                   
        xl25 = 0.d0                                                             
        if(d(68).gt.0.0d0.and.d(70).lt.0.d0)                              
     &  xl25 = min(d(68),abs(d(70)))                                      
        xl26 = xl24 - xl25                                                      
        xl27 = 0.d0                                                             
        xl28 = xl26                                                             
        xl29 = xl9                                                              
        xl30 = xl20                                                             
        xl31 = xl29 - xl30                                                      
c Schedule D through line 15                                                    
        dxl13 = d(70)                                                        
        dxl14 = xl22 + xl25
        if(dxl13.ge.0.0d0) then                                                 
            dxl15 = dxl13 - dxl14                                               
        else                                                                    
            dxl15 = dxl13 + dxl14                                               
        endif                                                                   
        xl32 = 0.d0                                                             
        xl33 = xl31 - xl32                                                      
        xl34 = xl28                                                             
        xl35  = xl33 + xl34                                                     
        if(xl31.gt.0.d0.and.dxl15.lt.0) then                                    
c Worksheet for xl32 and dxl16                                                  
          wxl1 = xl29                                                           
          wxl2 = divcap
          wxl3 = xl30                                                           
          wxl4 = max(0.d0,wxl2 - wxl3)                                          
          wxl5 = -dxl15
          if(wxl4.le.wxl5) then                                                 
            xl32 = wxl4                                                         
          else                                                                  
            xl32 = wxl5                                                         
          endif                                                                 
        else
c This is a guess
          wdxl5=0d0
        endif                                                                   
        dxl16 = xl32                                                            
        dxl17 = dxl16 + dxl15                                                   
        dxl18 = 0.d0                                                            
        dxl19 = max(dxl17 - dxl18,0.d0)                                         
        wdxl1 = max(0.d0, xl35 )                                                
        wdxl2 = exemp                                                           
        wdxl3 = tbinc1-gift01
        wdxl4 = wdxl2 - wdxl3
        if(sep.eq.2.or.wdxl4.le.0d0) then
           dxl20 = 0.d0                                                         
        else                  
           wdxl5=wdxl4                                                  
           if(wdxl1.gt.wdxl4) then 
              wdxl5 = wdxl4
           endif                                     
           if(wdxl4.ge.wdxl1) then
              wdxl5 = wdxl1 
           endif
           wdxl6 = wdxl4 - wdxl5                                                
           if(wdxl6.le.0.d0) then                                               
             dxl20 = 0.d0                                                       
           else                                                                 
             wdxl7 = max(0.d0,dxl19)                                            
             if(wdxl7.gt.wdxl6) dxl20 =  wdxl6                                  
             if(wdxl6.ge.wdxl7) dxl20 =  wdxl7                                  
           endif                                                                
        endif                                                                   
        xl33 = xl31 - xl32                                                      
        xl34 = xl28                                                             
c Part 4 of MA Schedule B (changes done 10/8/2020)                              
        xl35 = xl33 + xl34                                                      
        xl36 = wdxl5                                                                   
        xl37 = max(0.d0,xl35 - excxmp)                                          
        if(xl37.ge.divrec) then
         xl38 = divrec                                                          
        else                                                                    
         xl38 = xl37                                                            
        endif                                                                   
        xl39 = xl37 - xl38                                                      
        tbinc3 = xl38                                                           
        ainc = xl39                                                             
      endif        
c Total taxable B income                                                        
      taxbin = tbinc2 + tbinc3
      if(law.eq.2001.and..not.giftb) taxbin=max(0d0,taxbin-c(23))
c Schedule B, lines 35-39 (21-25 in 2001): unused exemptions come
c off dividends and short-term gains together. What is left counts
c as dividends first, so they lower the short-term gains first.
      if(law.ge.1999.and.(law.ne.2001.or.giftb)) then
         spare=0d0
         if(sep.eq.1) spare=max(0d0,
     &      exemp-max(0d0,binc-bded-gift01))
         left=max(0d0,xl35-spare)
         tbinc3=min(left,divrec)
         ainc=left-tbinc3
         taxbin=tbinc2+tbinc3
         excxmpd=0d0
         excxmps=0d0
      endif
c State Tax on B income (5%)
      if(law.ne.1989) then                                                      
        statxb=tab89(law)*max(0.d0,taxbin-excxmpd)  
      else                                                                      
        statxb=.05*b2inc+tab89(law)*max(0.0d0,b1inc)                           
      endif       
      rt=tab89(law)                                   
c State Tax on  A income (12%)                                                  
      if(in(law,1977,1989)) then 
         statxa=.10*ainc                                            
      elseif(in(law,1990,2022)) then 
         statxa=.12*max(0.d0,ainc-excxmps)
      elseif(law.ge.2023) then
         statxa=.085*max(0.d0,ainc-excxmps)
      endif
c Calculate C INCOME - long term capital gain income since 1996
      cinc = 0.                                                                 
c      if(law.ge.1997.and.d(70).ge.0) then                                   
      if(in(law,1996,1998)) cinc=gainc
      if(law.ge.1999) then                                                      
         dxl13 = d(70)                                                       
         dxl14 = xl22 + xl25
         if(dxl13.ge.0.0d0) then                                                
            dxl15 = dxl13 - dxl14                                               
         else                                                                   
            dxl15 = dxl13 + dxl14                                               
         endif                                                                  
         dxl16 = 0.d0                                                           
         if(dxl15.lt.0.d0) then                                                 
           wdxl1 = divrec
           wdxl2 = min(wdxl1,divcap)
           wdxl3 = abs(min(d(68),0.d0))                                      
           wdxl4 = max(0.d0,wdxl2 - wdxl3)                                      
           wdxl5 = -dxl15
           wdxl6 = min(wdxl4,wdxl5)                                             
           dxl16 = wdxl6                                                        
         endif                                                                  
         dxl17 = dxl16 + dxl15                                                  
         dxl18 = 0.d0                                                           
         dxl19 = max(dxl17 - dxl18,0.d0)                                        
         wdxl1 = max(0.d0,xl35)                                                 
         wdxl2 = exemp                                                          
         wdxl3 = tbinc1-gift01
         wdxl4 = wdxl2 - wdxl3
         if(sep.eq.2.or.wdxl4.le.0d0) then
           dxl20 = 0.d0                                                         
         else                                                                   
           if(wdxl1.gt.wdxl4) wdxl5 = wdxl4                                     
           if(wdxl4.ge.wdxl1) wdxl5 = wdxl1                                     
           wdxl6 = wdxl4 - wdxl5                                                
           if(wdxl6.le.0.d0) then                                               
             dxl20 = 0.d0                                                       
           else                                                                 
             wdxl7 = max(0.d0,dxl19)                                            
             if(wdxl7.gt.wdxl6) dxl20 =  wdxl6                                  
             if(wdxl6.ge.wdxl7) dxl20 =  wdxl7                                  
           endif                                                                
                                                                                
         endif                                                                  
         dxl21 = max(0.d0,dxl19 - dxl20)                                        
         cinc = dxl21                                                           
         cinc1 = dxl13                                                          
      endif                                                                     
                                                                                
c previous cinc lines do not work good                                          
c if(law.ge.1997.and.d(70).ge.0)cinc=max(0.d0,c(6)-exdedc)              
                                                                                
c State Tax on C income - long term capital gains income                        
      statxc = 0.                                                               
      if(law.ge.1996.and.law.le.2002) then
        statxc = .05*max(0.0d0,cinc)                                            
      elseif(law.ge.2003.and.law.le.2011) then                                  
        statxc = .053*max(0.0d0,cinc)                                           
      elseif(law.ge.2012.and.law.le.2013) then                                  
        statxc = .0525*max(0.0d0,cinc)                                          
      elseif(law.eq.2014) then                                                  
        statxc = .052*max(0.0d0,cinc)                                           
      elseif(law.eq.2015) then                                                  
        statxc = .0515*max(0.0d0,cinc)                                          
      elseif(law.ge.2016.and.law.le.2018) then                                  
        statxc = .051*max(0.0d0,cinc)                                           
      elseif(law.eq.2019) then
        statxc = .0505*max(0.0d0,cinc)                                          
      elseif(law.ge.2020) then
        statxc = .05*max(0d0,cinc)
      endif                                                                     
c The 7.5% surtax was on all tax through 1985 (1975 c. 684 s. 88,
c 1986 c. 555).
      pretax=(statxa+statxb+statxc) * surtax(law)
c Round exact half cents up, including tax after the surtax.
      half=.5d0*(rndup(pretax)-pretax)
      if(pretax.gt.0d0) pretax=pretax+2d0*half
c only single and joint filers can receive credits                              
c for 1995 and on only single, joint and head of household                      
c can receive credits: No Tax Status or Limited Income Credit                   
      if(law.le.1994) then
        if(mst.eq.1.or.mst.eq.7.or.mst.eq.4) then                               
          s=1                                                                   
        else if(mst.eq.2) then                                                  
          s=2                                                                   
        endif                                                                   
      elseif(law.ge.1995) then                                                  
        if(mst.eq.1) then                                                       
          s=1                                                                   
        elseif(mst.eq.2.or.mst.eq.7.or.mst.eq.4) then                           
          s=2                                                                   
        endif                                                                   
      endif                                                                     

c Massachusetts AGI
      bankadd=min(d(14),bnkintded)
      if(law.le.1995.and.law.ne.1978) then
c Both parts before deductions and exemptions, for every filing
c status (1983 c. 233 s. 21, 1985 c. 593 s. 4). Part A is less up to
c $1,000 of net capital loss (1973 c. 723 s. 2, 1986 c. 488 s. 27).
c Through 1988 binc has already lost deductions and exemptions.
        if(law.ge.1989) bagi=max(0d0,binc)
        agi=rndup(bagi+ainc1)
      else if(in(law,1996,1998)) then
c The three parts after losses (1994 c. 195 s. 18). The order of the
c losses doesn't change their sum.
        agi=max(0d0,binc)+max(0d0,divint+d(68)+gain)
      else if(law.ge.1999) then
c G.L. c. 62 s. 2(i). Floor Part B separately and add Schedules
c B and D after losses but before excess exemptions.
        agi = rndup(max(0d0,binc+bankadd)
     &      +max(0d0,xl35)+dxl19)
      else
c Keep the reported 1978 amount apart from the income test.
        agi = max(0d0,binc)+binc1+max(0d0,d(68)+d(70))+bankadd
      endif
c no tax status determination and sales tax credit                              
      agi = max(0.d0,agi)        
c Keep the old credit for separate filers and 1981-83.
      if(law.lt.1984.and.(law.gt.1980.or.s.eq.0))
     &   scred=8d0*d(7)+4d0*d(8)
c Letter Rulings 81-3 and 81-5 give limits of 3000 and 5000.
      if(s.ne.0) then
c Compare whole cents, without TAXSIM's .001 dividend, so income
c at a limit doesn't exceed it (section 5(a)).
         testagi=wcent(agi,d)
         if(law.le.1982) then
c The rulings don't define total income before 1983. Count a whole
c net gain, and dividends and interest before any net loss.
            divint=d(12)+d(14)
            if(.not.ispuf) divint=divint-.001d0
            testagi=wcent(bagi+max(0d0,divint)
     &         +max(0d0,d(68)+d(70)),d)
         endif
         ntsr=nts(law,s)
         licrr=14000d0
         if(s.eq.2) then
            if(law.le.1994) then
               licrr=21000d0
            else
               numdep=int(d(8))
               ntsr=ntsr+numdep*1000d0
               licrr=licrh(law)+numdep*1750d0
               if(mst.eq.2) then
                  ntsr=ntsr+add(law)
                  licrr=licrm(law)+numdep*1750d0
               endif
            endif
         endif
c Through 1986 tax could not reduce income below the floor. For
c 1976 and 1980 see ACIR, Significant Features of Fiscal Federalism,
c 1976-77 (vol. II, p. 196) and 1979-80 (p. 113).
c Subtract half, set above, from the credit so half cents of tax
c round up.
         if(testagi.le.ntsr) then
            ntscr=pretax
         else if(law.le.1986) then
            txcr=max(0d0,pretax-(testagi-ntsr)-half)
         else if(testagi.le.licrr) then
            txcr=max(0d0,pretax-.1d0*(testagi-ntsr)-half)
         endif
      endif
      taxbc=pretax
c   tax can not reduce income below a certain point                             
c     Credits                                                                   
      credit=ntscr + txcr + scred + min(d(38),1000.0d0)
c 4% Surtax on Taxable Income over $1,000,000
      if(law.le.2022) then 
         surt04=0d0
      elseif(law.ge.2023) then 
c Section 4(d) adds the three parts' taxable income, after each
c part's own exemption. One part's loss can't reduce another's.
         stinc=max(0d0,ainc-excxmps)+max(0d0,taxbin-excxmpd)
     &        +max(0d0,cinc)
         excess=max(0d0,stinc-stthres(law))
         surt04=.04*excess
      endif
      statax=max(0.0d0,pretax-credit+surt04)
c ACIR 1976-77 Table 111 and 1979-80 Table 82. Carry the 1976
c limit forward on income before exemptions. Refund any excess.
      if(law.le.1980.and.s.ne.0) then
         if(testagi.le.5000d0) then
c A filer claimed as a dependent has no personal exemption.
            scred=4d0*max(1d0,d(7))+8d0*d(8)
            statax=statax-scred
            credit=credit+scred
         endif
      endif
c 1997-2000 State Earned Income Credit 10% of federal                          
c 2001-2015 State Earned Income Credit 15% of federal                           
c 2016+ State Earned Income Credit 23% of federal                               
      earncr = 0.d0                                                             
      if(law.ge.1997) then                                                      
        earncr = eicr(law)*c(59)                                           
        statax=statax-earncr
        credit=credit+earncr
      endif

c 2021 dependent care and household dependent credits (TIR 22-5).
      chcr=0
      ctc=0
      if(law.ge.2021.and.sep.eq.1) then
c In 2021 c.62 sections 1(c) and 6(x) use the 2005 Code.
        num=min(2,ndeplt(13,d))
        chcr=min(macare(d,c,law),num*ctca(law))
c Form 1 lines 45 and 46 are alternatives.
        ctc=ndep*180
        if(chcr.gt.ctc) then 
           ctc=0
        else
           chcr=0
        endif
      endif      

      credit=credit+ctc+chcr
      statax=statax-ctc-chcr

c Circuit Breaker Credit for property tax of seniors
      cbcred = 0.d0                                                             
c Section 6(k)(2) excludes filers claimed as dependents.
      if(law.ge.2001.and.sep.eq.1.and.d(9).gt.0d0
     &   .and.d(105).eq.0d0) then
         hymax = 0.d0                                                           
         if(mst.eq.1) then                                                      
           hymax = hymaxs(law)                                                  
         else if(mst.eq.2.or.mst.eq.5) then                                     
           hymax = hymaxm(law)                                                  
         else if(mst.eq.4.or.mst.eq.7) then                                     
           hymax = hymaxh(law)                                                  
         endif                                                                  
         cbcred=macbcr(d,c,law,hymax,cbmax(law),sedagi,closs,
     &      hy,blind+ageex+depex)
         statax=statax-cbcred
         credit=credit+cbcred 
         rcred=cbcred
      endif                      
c A refund's exact half cent rounds up too, away from zero.
      if(law.ge.1997.and.statax.lt.0d0) statax=statax-4d0*half

      taxinc = taxbin + ainc + cinc
      if(law.ge.1999) taxinc=max(0d0,taxbin-excxmpd)
     &                      +max(0d0,ainc-excxmps)+cinc
c Reported only. The payroll deduction ends in half cents.
      taxinc=rndup(taxinc)
      call ma62f(law,d(105),statax,rebate)
      if(int(extnd(30)).eq.122) write(*,ma22)
      return                                                                    
      end                                                                       
      subroutine matax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then
         call matax77(d,c,statax,law)
      else
         call magifts(d,c,statax,law)
      endif
      return
      end

c The first cent of interest when gifts are larger than all other
c Part B income. In a Massachusetts bank the gift covers it, in
c another it isn't, and the input doesn't name the bank. The rate
c is then the one without the gift, as before gifts counted.
      subroutine magifts(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255),dcopy(255),ccopy(255),saved(25)
      logical nogift,covers
      logical, save :: open(2)=.false.
      double precision, save :: with(2)=0d0,without(2)=0d0
      common/magiftc/nogift,covers
      common/calc/state(25)
      common/mtrstep/fdiff,mtr
      k=1
      if(d(4).eq.-1d0) k=2
      nogift=.false.
      covers=.false.
      if(fdiff.eq.0d0) open(k)=.false.
      dcopy=d
      ccopy=c
      call matax22(d,c,statax,law)
      if(fdiff.eq.0d0) open(k)=covers
      if(.not.open(k).or.(fdiff.ne.0d0.and.mtr.ne.14)) return
      saved=state
      nogift=.true.
      call matax22(dcopy,ccopy,other,law)
      nogift=.false.
      state=saved
      if(fdiff.eq.0d0) then
         with(k)=statax
         without(k)=other
      else
         statax=with(k)+other-without(k)
      endif
      end

      double precision function giftinc(d,c,sep)
c Gains or dividends that option 49 leaves out of the federal return.
c Massachusetts taxes them, so the limit on gifts counts them.
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      common /psubr/ dummy(13),extnd(0:100)
      giftinc=0d0
      i=int(extnd(49))
      if(i.eq.68.or.i.eq.70)
     &   giftinc=max(-3000d0/sep,d(68)+d(70))-c(6)
      if(i.eq.12) giftinc=max(0d0,d(12)-c(4))
      end

      subroutine ma62f(law,dependent,statax,rebate)
c Chapter 62F refunded 14.0312% of 2021 liability in 2022.
c Option 27 defaults to the payment year, using that return as
c a proxy. Mode 1 uses the 2021 return and mode 2 omits the refund.
      implicit double precision(a-h,o-z)
      rebate=0d0
      if(dependent.eq.0d0)
     &   rebate=rebatef(.140312d0*max(0d0,statax),law,2021,2022)
      statax=statax-rebate
      return
      end

      subroutine matax22(d,c,statax,law) 
c 2024 guessed at xmps,xhpd,xmpo,xmplim,eicr                                 
c nts,hymax*,
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      double precision macbcr,fedsed
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/times/zitem,ptax,txrate,h                                          
      common/xcom/xa(55)
      namelist/nml/excxmp,excxmpd,excxmps,taxinc,xlin2,
     & xlin3,xlin4,xlin5,xlin6,binc1,taxsimid,
     & statxa,statxb,statxc,
     & tbinc1,tbinc2,tbinc3,exemp,b1inc,b2inc,binc,bded
c     & xl36,xl37,xl38,xl39,cinc,cinc1,statax,ainc
      namelist/macg/xl20,xl21,xl22,xl23,xl24,xl25,xl26,xl27,xl28,xl29,
     & xl30,xl31,xl32,xl33,xl35,wdxl1,wdxl2,wdxl3,wdxl4,wdxl5,wdxl6                                                               
     & ,dxl13,dxl14,dxl15                                                

      common/mtrstep/fdiff,mtr
      logical nogift,covers
      common/magiftc/nogift,covers
      double precision, save :: held0(2)=0d0,bank0(2)=0d0
      double precision, save :: room0(2)=0d0,gift0(2)=0d0
      logical gone
      logical, save :: few(2)=.false.,mixed(2)=.false.
      dimension d(255), c(255), q(255)
      integer s, sep                                                            
      logical in
      double precision macare
      double precision blind, bus, ch, fica, rnt, scred, ntscr                  
      double precision ntsr, licrr,loss1,loss2                                  
      dimension xmps(2022:last),xmplim(2022:last)             
      dimension xmpd(2022:last), xmpo(2022:last)                 
      dimension eicr(2022:last)                 
c 2001+ Curcuit Breaker Credit d9>0, sep=1                                      
c cbmax,hymaxs,hymaxh,,hymaxm will have actual amounts for 2021-2023            
      dimension cbmax(2022:last),                                               
     & hymaxs(2022:last),hymaxh(2022:last),hymaxm(2022:last)                    
      dimension ctca(2022:last)
      dimension stthres(2023:last)
      data stthres/1000000d0,1053750d0,1083150d0/
      data ctca/240,310d0,440d0,las*440d0/
      data cbmax/1200.d0,2590d0,2730d0,2820d0/                                                       
c do not forget to change cbmax,hymax(s),(m),(h) for years 2022 and 23          
c hymax[shm] from Schedule CB                                                                               
      data hymaxs/64000d0, 69000d0, 72000d0,las* 75000d0/                                 
      data hymaxh/80000d0, 86000d0, 91000d0,las* 94000d0/                                 
      data hymaxm/96000d0,103000d0,109000d0,las*112000d0/
c                                                                               
      data eicr/.3d0,2*.4d0,las*.4d0/                                 
      data xmps  /3*4400.0d0,las*4400d0/                  
      data xmpd  /3*1000.0d0,las*1000d0/                                 
      data xmpo  /3* 700.0d0,las* 700d0/                                            
      data xmplim/3*8800.0d0,las*8800d0/                                           

c   condition for receiving extra exemptions                                    

      taxsimid=d(100)
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      blind=0.                                                                  
      bus=0.                                                                    
      ch=0.                                                                     
      fica=0.                                                                   
      ntscr=0.                                                                  
      rnt=0.                                                                    
      scred=0.                                                                  
      s=0                                                                       
      txcr=0.                                                                   
      rt=0.                                                                     
c  'x' is  marital status binary variable                                       
      x=0.                                                                      
      hy=c(2)+d(91)-c(79)+d(41)
      if(mst.ne.3.or.mst.ne.6) x=1.                            

c Exemptions                      
      if(mst.eq.2) then                                                         
         txp=min(d(7)*xmps(law),xmplim(law))                                
      elseif(mst.eq.4.or.mst.eq.7) then 
         txp=6800                                
      else
         txp=xmps(law) 
      endif       

      edical=c(20)                                                         
      edxmp = edical*x                                                          
c Blind and Dependent Exemptions                                                
      blind=d(10)*2200.                                                      
      ageex = d(9)*xmpo(law)                                                 
      depex = d(8)*xmpd(law)                                                 
      exemp=(d(8)*xmpd(law))+(d(9)*xmpo(law))+txp+edxmp+blind             

      if(d(68).gt.0.d0) then 
         ainc = d(68)
      else
         ainc = 0.
      endif

c Income part MA Form 1                                                         
c  calculate B INCOME; taxed at approximately 5%                                
c  uses federal agi definitions (w/adjustments) from previous years             
c Schedule X line 6 adds back the federal excess loss from 2022.
      call mabiz(d,c,law,schedc,schede)
      b1inc=d(11)+(schedc+schede+c(226))+d(21)
      b2inc=d(72)+d(24)+d(23)+d(20)+d(19)
c Form 1 line 5b. A dependent gets the same $100 as other singles.
c https://www.mass.gov/doc/2023-form-1-massachusetts-resident-
c income-tax-return/download#page=2
      if(law.le.2023) then    
        bnkintded=100d0*max(1d0,d(7))
      else
        bnkintded=0
      endif
      binc = b1inc+b2inc+c(78)+max(0d0,d(14)-bnkintded)

c Deductions part MA Form 1                                                    
c Amount paid to Soc. Sec , Medicare
      sedagi=fedsed(d,c)
      closs=cbloss(d,c,law)
      call sstax(d,c,law)
      fica=min(2000d0,c(183))+min(2000d0,c(184))

c  50% rental deduction                                                         
      if(law.ge.2023) then
         rnt=min(d(160)*.5,4000.d0/sep) 
      else
         rnt=min(d(160)*.5,3000.d0/sep) 
      endif
c deductions for fica, emp bus and moving, oth adj, and alimony
      bded=fica+d(27)+d(26)+d(30)+d(62)
c Form 1 line 14 and G.L. c. 62 sec. 3(B)(a). Rent also offsets
c Schedule E profits in Part B. Take the others, with rent, off all
c income that is surely Part B (see surema).
      old=min(bded,c(37)+d(14)+d(20)+d(72)+d(82))+rnt
      sure=surema(d,binc,bnkintded,bded+rnt,exemp,law,old)
      bded=max(old,min(bded+rnt,sure))
c Schedule Y, G.L. c.62 s.3(B)(a)(13). Take current gifts off
c Part B before exemptions, even on the federal standard trial.
c Earlier federal rules can hide income that a gift would then
c come off twice. Match the standard trial in tcalc.
      if(law.ge.2023.and.int(d(101)).ge.2023) then
         k=1
         if(d(4).eq.-1d0) k=2
         gift=c(23)
         prop=portprop(d,law)
         i49=int(extnd(49))
         q=d
         if(i49.gt.0.and.i49.le.255) q(i49)=0d0
         if(i49.eq.79) prop=0d0
         busnet=sum(q(74:79))+q(213)+max(0d0,q(73))
         if(extnd(86).gt.0d0) busnet=q(142)
c mabiz keeps a profit or loss that option 49 leaves out of the
c federal return, so count it here too.
         busnet=busnet+d(17)+d(211)+d(214)+d(212)+d(215)-prop
         excess=max(0d0,max(0d0,eblf(law,d)-busnet)-c(226))
c The federal limit on gifts lacks an income that option 49 leaves out.
         omit=0d0
         if(any(i49.eq.[11,14,20,21,72,73,74,75,76,77,78,79,82,213]))
     &      omit=max(0d0,d(i49))
c mabiz keeps a business profit or loss that option 49 leaves out, so
c it counts for the limit with its sign.
         omitb=0d0
         if(any(i49.eq.[17,211,212,214,215])) omitb=d(i49)
c The same goes for a deduction in nonprop.
         if(i49.eq.21) omitb=min(0d0,d(21))
         if(omit.gt.0d0.or.omitb.ne.0d0.or.
     &      (i49.ge.58.and.i49.le.60).or.any(i49.eq.[12,68,70])) then
            call stategifts(d,cash,asset)
c The state counts a gift that option 49 leaves out, too.
            if(i49.eq.58) cash=d(58)
            if(i49.eq.59.or.i49.eq.60) asset=d(59)+d(60)
            omit2=giftinc(d,c,1d0*sep)
            base=max(0d0,fagimore(d,c,excess+omit+omitb+omit2)
     &         -agimill(law))
            call giftlimit(base,cash,asset,pc1,pc2)
            gift=cash+asset
         endif
c Schedule B taxes interest from banks outside Massachusetts, and
c a gift can't reduce it. The input doesn't say where the bank is,
c so gifts reduce no interest. Nor do they reduce positive
c otherprop, which can hold nonqualified dividends (Schedule B) as
c well as rents and royalties. On separate returns the exemption
c can't reduce Schedule B either, so keep room for it. For 2023
c TAXSIM exempts $100 of bank interest wherever the bank is. Take
c the same amount off the gift, so that the tax isn't too low.
c Income may also be too low already. Negative nonprop can be an
c IRA contribution, which Massachusetts doesn't allow. Positive
c otherprop lets more of a business loss through section 461(l),
c but dividends wouldn't. Gifts count only above those amounts.
         held=max(0d0,-d(21))
c Work out the loss over this law year's limit without that part,
c as form461 does, less what the federal return already added back:
c excess, from above.
         held=held+excess
         bank=min(1d0*bnkintded,max(0d0,d(14)))
c An item that option 49 leaves out of c(78) or c(8) isn't in Part B
c either. For otherprop, which can be dividends, that comes last.
         gone=(i49.ge.73.and.i49.le.79).or.i49.eq.82.or.i49.eq.213
         if(gone.and.i49.ne.79) held=held+omit
         if(i49.eq.79) bank=bank+omit
         roomb=binc-max(0d0,d(14)-bnkintded)-prop-bded
         if(sep.eq.2) roomb=roomb-exemp
c A marginal step moves none of these amounts. Another reading of
c the columns could need the opposite.
         if(fdiff.eq.0d0.and..not.nogift) then
            gift0(k)=gift
            held0(k)=held
            bank0(k)=bank
            few(k)=d(14).lt.bnkintded
            room0(k)=roomb
            mixed(k)=max(0d0,d(14)-bnkintded)+prop.gt.0d0
            covers=gift.gt.held+max(0d0,binc-bded).and.
     &         d(14).lt.max(bnkintded,.005d0)
         else
            held=held0(k)
            bank=bank0(k)
c Unless the gift is larger than all of it in every reading.
            if(mixed(k).and.gift0(k)-held.lt.binc-bded) roomb=room0(k)
c The first $100 of interest: exempt in a Massachusetts bank only.
c A gift over the room, if nonprop is alimony: another does nothing.
            if((mtr.eq.14.and.few(k)).or.(gone.and.mtr.eq.i49).or.
     &         (held.gt.0d0.and.gift0(k).gt.room0(k))) gift=gift0(k)
         endif
         if(nogift) gift=0d0
         bded=bded+max(0d0,min(gift-held,roomb)-bank)
      endif
c Income after deductions                                                       
      tbinc1 = max(0.d0,binc - bded)

c Income after exemptions                                                       
      tbinc2 = max(0.d0,tbinc1 - exemp)
c A INCOME; taxed at 10%; after 1990 taxed at 12%                   
      stcg = max(0d0,d(68))                                    
      exded = 0.                                                                
      exdedc = 0.                                                               
      bagi=0.                            
      exded=-1                                              
c Specific order in which deductions/exemptions must be taken                   

c Interest(other than MA State) and Dividend income (MA Sch B)
c Applicable to tax years beginning on or after January 1,1999,
c the tax rate on dividends and interst (other than interst from
c Massachusetts banks) is LOWERED from 12% to 5.95%
      binc1 = 0.d0
      tbinc3 = 0.d0
      divrec = max(d(12),d(176)+d(177))
      excxmp =0.d0 
      excxmpd=0.d0
      excxmps=0.d0
      excxmpl=0.d0
      if(c(6).ge.0) then
         binc1 = divrec
c Taxpayer has dividends&capital loss                                           
         xlin2 = min(divrec,2000.0d0)                                          
         xlin3 = abs(min(d(68),0.0d0))                                      
         xlin4 = max(0.0d0,xlin2 - xlin3)                                      
         xlin5 = abs(c(6))                                                
         xlin6 = min(xlin4,xlin5)                                              
         binc1 = divrec-xlin6                                                  
      endif                                                                   

c G.L. c. 62, sec. 3(A)(b) and (C)(b). Separate filers cannot
c use excess exemptions on Schedule B or Schedule D line 20.
      if(binc-bded.lt.exemp.and.sep.eq.1)                                     
     &  excxmp = exemp - max(0.0d0,binc-bded)   
      if(excxmp.gt.0.d0) then 
         excxmpd=min(excxmp,d(12))
         excxmp=max(0.d0,excxmp-excxmpd)
      endif
c Excess exemptions for STCG income
      if(excxmp.gt.0.d0) then 
         excxmps=min(excxmp,max(0.d0,ainc))
         excxmp=excxmp-excxmps
      endif                                                                   
c Excess exemptions for LTCG income                                             
      if(excxmp.gt.0.d0) then
         excxmpl=excxmp
      endif
c Part 1 of MA Schedule B                                                       
      xl9 = max(d(12),d(176) + d(177))                               
c Schedule B through line 31                                                    
      xl19 = d(68)                                                         
      xl20 = 0.d0                                                             
      xl21 = 0.d0                                                             
      xl22 = 0.d0                                                             
      xl23 = 0.d0                                                             
c guess
      wdxl5=0d0
      if(d(68).lt.0.d0) then                                               
c Taxpayer has dividends&capital loss                                           
         xl20 = min(2000.d0,min(divrec,abs(d(68))))
         xl21 = d(68) + xl20                                                
         if(xl21.lt.0.d0.and.d(70).gt.0.d0)                                 
     &    xl22 = min(abs(xl21),d(70))                                        
        xl23 = xl21 + xl22                                                    
      endif                                                                   
      xl24 = max(0.d0,xl19)                                                   
      xl25 = 0.d0                                                             
      if(d(68).gt.0.0d0.and.d(70).lt.0.d0)                              
     &   xl25 = min(d(68),abs(d(70)))                                      
      xl26 = xl24 - xl25                                                      
      xl27 = 0.d0                                                             
      xl28 = xl26                                                             
      xl29 = xl9                                                              
      xl30 = xl20                                                             
      xl31 = xl29 - xl30 
c Schedule D through line 15                                                    
      dxl13 = d(70)                                                        
      if(dxl13.lt.0.and.xl24.gt.0) then 
         dxl14=min(-dxl13,xl25)
      elseif(dxl13.gt.0.and.xl21.lt.0) then                     
         dxl14=min(dxl13,-xl21)
      else
         dxl14=0
      endif                    
                      
      if(dxl13.ge.0.0d0) then                                                 
         dxl15 = dxl13 - dxl14                                               
      else                                                                    
         dxl15 = dxl13 + dxl14                                               
      endif                                                                   
      xl32 = 0.d0                                                             
      xl33 = xl31 - xl32                                                      
      xl34 = xl28                                                             
      xl35  = xl33 + xl34                                                     
       if(extnd(30).eq.122)write(*,macg)
      if(xl31.gt.0.d0.and.dxl15.lt.0) then                                    
c Worksheet for xl32 and dxl16                                                  
         wxl1 = xl29                                                           
         wxl2 = min(2000.d0,wxl1)                                              
         wxl3 = xl30                                                           
         wxl4 = max(0.d0,wxl2 - wxl3)                                          
         wxl5 = -dxl15
         if(wxl4.le.wxl5) then                                                 
            xl32 = wxl4                                                         
         else                                                                  
            xl32 = wxl5                                                         
         endif                                                                 
      else
c This is a guess
        wdxl5=0d0
      endif                                                                   
      dxl16 = xl32                                                            
      dxl17 = dxl16 + dxl15                                                   
      dxl18 = 0.d0                                                            
      dxl19 = max(dxl17 - dxl18,0.d0)                                         
      wdxl1 = max(0.d0, xl35 )                                                
      wdxl2 = exemp                                                           
      wdxl3 = tbinc1                                                          
      wdxl4 = wdxl2 - wdxl3                                                   
      if(sep.eq.2.or.wdxl4.le.0d0) then
         dxl20 = 0.d0                                                         
      else                  
         wdxl5=wdxl4                                                  
         if(wdxl1.gt.wdxl4) then 
            wdxl5 = wdxl4
         endif                                     
         if(wdxl4.ge.wdxl1) then
            wdxl5 = wdxl1 
         endif
         wdxl6 = wdxl4 - wdxl5                                                
         if(wdxl6.le.0.d0) then                                               
            dxl20 = 0.d0                                                       
         else                                                                 
            wdxl7 = max(0.d0,dxl19)                                            
            if(wdxl7.gt.wdxl6) dxl20 =  wdxl6                                  
            if(wdxl6.ge.wdxl7) dxl20 =  wdxl7                                  
         endif                                                                
      endif    
      xl33 = xl31 - xl32                                                      
      xl34 = xl28                                                             
c Part 4 of MA Schedule B (changes done 10/8/2020)                              
      xl35 = xl33 + xl34                                                      
      xl36 = wdxl5                                                                   
      xl37 = max(0.d0,xl35 - excxmp)                                          
      if(xl37.ge.d(12)) then                                               
         xl38 = divrec                                                          
      else                                                                    
         xl38 = xl37                                                            
      endif                                                                   
      xl39 = xl37 - xl38                                                      
      tbinc3 = xl38                                                           
      ainc = xl39                                                             

c Total taxable B income                                                        
c Unused exemptions come off dividends and short-term gains
c together. What is left counts as dividends first.
      spare=0d0
      if(sep.eq.1) spare=max(0d0,exemp-max(0d0,binc-bded))
      rest=max(0d0,xl35-spare)
      tbinc3=min(rest,xl9)
      ainc=rest-tbinc3
      excxmpd=0d0
      excxmps=0d0
      taxbin = tbinc2 + tbinc3

c State Tax on B income (5%)                                                    
      rt=.05d0                                  
      statxb=rt*max(0.d0,taxbin-excxmpd)

c State Tax on  A income (12%)
      if(law.eq.2022) then                                                   
         statxa=.120*max(0.d0,ainc-excxmps)
      else
         statxa=.085*max(0.d0,ainc-excxmps)
      endif
c Calculate C INCOME - long term capital gain income since 1997                 
      cinc = 0.                                                                 
      dxl13 = d(70)                                                       
      dxl14 = xl22 + xl25
      if(dxl13.ge.0.0d0) then                                                
         dxl15 = dxl13 - dxl14                                               
      else                                                                   
         dxl15 = dxl13 + dxl14                                               
      endif                                                                  
      dxl16 = 0.d0                                                           
      if(dxl15.lt.0.d0) then                                                 
         wdxl1 = d(12)                                                     
         wdxl2 = min(wdxl1, 2000.d0)                                          
         wdxl3 = abs(min(d(68),0.d0))                                      
         wdxl4 = max(0.d0,wdxl2 - wdxl3)                                      
         wdxl5 = -dxl15
         wdxl6 = min(wdxl4,wdxl5)                                             
         dxl16 = wdxl6                                                        
      endif                                                                  
      dxl17 = dxl16 + dxl15                                                  
      dxl18 = 0.d0                                                           
      dxl19 = max(dxl17 - dxl18,0.d0)                                        
      wdxl1 = max(0.d0,xl35)                                                 
      wdxl2 = exemp                                                          
      wdxl3 = tbinc1                                                         
      wdxl4 = wdxl2 - wdxl3                                                  
      if(sep.eq.2.or.wdxl4.le.0d0) then
         dxl20 = 0.d0                                                         
      else                                                                   
         if(wdxl1.gt.wdxl4) wdxl5 = wdxl4                                     
         if(wdxl4.ge.wdxl1) wdxl5 = wdxl1                                     
         wdxl6 = wdxl4 - wdxl5                                                
         if(wdxl6.le.0.d0) then                                               
            dxl20 = 0.d0                                                       
         else                                                                 
            wdxl7 = max(0.d0,dxl19)                                            
            if(wdxl7.gt.wdxl6) dxl20 =  wdxl6                                  
            if(wdxl6.ge.wdxl7) dxl20 =  wdxl7                                  
         endif                                                                
                                                                                
      endif                                                                  
      dxl21 = max(0.d0,dxl19 - dxl20)                                        
      cinc = dxl21                                                           
      cinc1 = dxl13                                                          

c State Tax on C income - long term capital gains income                        
      statxc = .05*max(0d0,cinc)
      pretax=statxa+statxb+statxc               
c only single and joint filers can receive credits                              
c for 1995 and on only single, joint and head of household                      
c can receive credits: No Tax Status or Limited Income Credit                   
      if(mst.eq.1) then                                                       
         s=1                                                                   
      elseif(mst.eq.2.or.mst.eq.7.or.mst.eq.4) then                           
         s=2                                                                   
      endif                                                                   

c Massachusetts AGI                                                             
c add back the Mass. bank interest deduction (AGI worksheet line 4);
c the deduction is repealed from 2024, and line 4 is reserved.
c Keep separate filers' reported AGI. They get neither credit.
      agi = max(0d0,binc+min(d(14),bnkintded))
      if(sep.eq.2) then
         agi = agi+max(0d0,xl33)+max(0d0,d(68)+d(70))
      else
c Section 2(c)(2)(a). Schedules B and D use each loss once,
c before exemptions. A Part B loss cannot offset either.
         agi = agi+max(0d0,xl35)+dxl19
      endif

c Section 5(a). Test and tax whole cents, without the .001 dividend.
c 1d-7 keeps an exact half cent of tax from rounding down.
      testagi = wcent(agi-agimill(int(d(101))),d)
      if(s.eq.1) then
         if(testagi.le.8000d0)then
            ntscr=pretax                                                       
         else if(testagi.le.14000d0) then
            txcr=max(0d0,pretax-.1d0*(testagi-8000d0)-1d-7)
         endif                                                                 
      else if(s.eq.2) then                                                     
         numdep = int(d(8))                                                 
         if(mst.eq.7.or.mst.eq.4) then                                         
            ntsr  = 14400                                                
            licrr = 25200                                                 
         elseif (mst.eq.2) then                                                
            ntsr  = 14400+2000                                     
            licrr = 28700
         endif             
         if(testagi.le.ntsr+numdep*1000d0) then
            ntscr=pretax
         else if(testagi.le.licrr+numdep*1750d0) then
            txcr=max(0d0,pretax-1d-7-
     &           .1d0*(testagi-ntsr-numdep*1000d0))
         endif                                                                 
      endif                                                                     
      taxbc=pretax
c   tax can not reduce income below a certain point                             
c     Credits                                                                   
      credit=ntscr + txcr + min(d(38),1000.0d0)
c 4% Surtax on Taxable Income over $1,000,000
      if(law.le.2022) then 
         surt04=0d0
      elseif(law.ge.2023) then 
c Section 4(d) adds the three parts' taxable income, after each
c part's own exemption. One part's loss can't reduce another's.
         stinc=max(0d0,ainc-excxmps)+max(0d0,taxbin-excxmpd)
     &        +max(0d0,cinc)
         excess=max(0d0,stinc-stthres(law))
         surt04=.04*excess
      endif
      statax=max(0.0d0,pretax-credit+surt04)
c 1997-2000 State Earned Income Credit 10% of federal                          
c 2001-2015 State Earned Income Credit 15% of federal                           
c 2016+ State Earned Income Credit 23% of federal                               
      earncr = eicr(law)*c(59)                                           
      statax=statax-earncr
      credit=credit+earncr
      chcr=0d0
      numctc=nmadep(d,law)
      if(sep.eq.2) then
         ctc=0d0
      elseif(in(law,2021,2022)) then
c Age 65 alone does not qualify for the line 45 care credit.
         chcr=min(min(2,numlt(13,d))*ctca(law),macare(d,c,law))
         ctc=numctc*180.d0
         if(ctc.gt.chcr) then
            chcr=0
         else
            ctc=0
         endif
      else
         ctc=numctc*ctca(law)
      endif
      credit=credit+chcr+ctc
      statax=statax-chcr-ctc

c Circuit Breaker Credit for property tax of seniors
      cbcred = 0.d0                                                             
c Section 6(k)(2) excludes filers claimed as dependents.
      if(sep.eq.1.and.d(9).gt.0d0.and.d(105).eq.0d0) then
         hymax = 0.d0                                                           
         if(mst.eq.1) then                                                      
           hymax = hymaxs(law)                                                  
         else if(mst.eq.2.or.mst.eq.5) then                                     
           hymax = hymaxm(law)                                                  
         else if(mst.eq.4.or.mst.eq.7) then                                     
           hymax = hymaxh(law)                                                  
         endif                                                                  
         cbcred=macbcr(d,c,law,hymax,cbmax(law),sedagi,closs,
     &      hy,blind+ageex+depex)
         statax=statax-cbcred
         credit=credit+cbcred 
         rcred=cbcred
      endif                      

      taxinc=max(0d0,taxbin-excxmpd)+max(0d0,ainc-excxmps)+cinc
      call ma62f(law,d(105),statax,rebate)
      if(int(extnd(30)).eq.-10) write(8,nml)
      return                                                                    
      end                                                                       

c Income that surely has room for all deductions of Part B, deds.
c otherprop can hold dividends, and intrec interest from other banks.
c Both are taxed apart from Part B. If the rest of the income can't
c take all of need, the answer depends on them. Then return no room,
c so that the older, narrower limit stays. On a separate return the
c exemptions can't move to dividends (sec. 3(A)(b)), so the rest has
c to take them as well.
      double precision function surema(d,binc,exempt,deds,exemp,law,
     & old)
      implicit none
      double precision d(255),binc,exempt,deds,exemp,portprop
      double precision need,open,old
      logical maroom,mabank
      integer law
      open=max(0d0,portprop(d,law))+max(0d0,d(14)-exempt)
      need=deds
      if(d(2).eq.3d0.or.d(2).eq.6d0) need=deds+exemp
      surema=-1d99
      if(maroom((open.le.0d0.or.need.le.binc-open).and.
     &   mabank(d,binc,exempt,deds,exemp,law,old))) surema=binc
      end

c TAXSIM exempts the first interest, up to exempt, as if a
c Massachusetts bank had paid it. For another bank the tax is too
c low, and the older limit, old, can hide that. True if the wider
c deduction lowers the tax by at least twice the tax on that
c interest, so that it is nearer the law for either bank.
      logical function mabank(d,binc,exempt,deds,exemp,law,old)
      implicit none
      double precision d(255),binc,exempt,deds,exemp,old,free,left
      double precision inc(3),loss,agi,cap,rate,mapool,now,wcent
      integer law
      free=min(max(0d0,d(14)),exempt)
      mabank=.true.
      if(free.le.0d0) return
c Dividends, short-term and long-term gains after losses.
      loss=max(0d0,-d(68)-d(70))
      inc(1)=max(0d0,d(12)-min(loss,2d3))
      inc(2)=max(0d0,d(68)+min(0d0,d(70)))
      inc(3)=max(0d0,d(70)+min(0d0,d(68)))
      rate=.12d0
      if(law.ge.2023) rate=.085d0
c Limited Income Credit: the most tax for a low income.
c Whole cents leave out what TAXSIM adds to dividends.
      agi=wcent(max(0d0,binc+free)+sum(inc),d)
      cap=1d99
      if(d(2).eq.1d0) then
         if(agi.le.14d3) cap=agi-8d3
      elseif(d(2).eq.2d0) then
         if(agi.le.28700d0+1750d0*d(8)) cap=agi-164d2-1d3*d(8)
      elseif(d(2).eq.4d0.or.d(2).eq.7d0) then
         if(agi.le.252d2+1750d0*d(8)) cap=agi-144d2-1d3*d(8)
      endif
      cap=.1d0*max(0d0,cap)
      left=binc-min(deds,binc)-exemp
      now=mapool(d,left,0d0,inc,rate,cap,law)
      mabank=mapool(d,binc-old-exemp,0d0,inc,rate,cap,law)-now.ge.
     &   2d0*(mapool(d,left,free,inc,rate,cap,law)-now)-1d-9
      end

c Tax if Part B has left after exemptions. Below zero the unused
c exemptions lower dividends and other interest, then gains, but
c not on a separate return. From 2023 with the surtax of 4 percent
c on what all parts have over the threshold, section 4(d).
      double precision function mapool(d,left,free,inc,rate,cap,law)
      implicit none
      integer law
      double precision d(255),left,free,inc(3),rate,cap,x,y,all
      double precision stthres(2023:2025)
      data stthres/1000000d0,1053750d0,1083150d0/
      x=0d0
      if(d(2).ne.3d0.and.d(2).ne.6d0) x=max(0d0,-left)
      y=max(0d0,inc(1)+free-x)
      x=max(0d0,x-inc(1)-free)
      mapool=.05d0*(max(0d0,left)+y+max(0d0,inc(3)-max(0d0,x-inc(2))))
     &   +rate*max(0d0,inc(2)-x)
      mapool=min(cap,mapool)
      if(law.lt.2023) return
      all=max(0d0,left)+y+max(0d0,inc(3)-max(0d0,x-inc(2)))
     &   +max(0d0,inc(2)-x)
      mapool=mapool+.04d0*max(0d0,all-stthres(min(law,2025)))
      end

c Whether the deductions have room, as the return itself decides it.
c Every first run sets it anew. A marginal run keeps it, so that its
c cent can't take the deduction off the rest of the income.
      logical function maroom(now)
      implicit none
      logical now
      logical, save :: room=.false.
      double precision fdiff
      integer mtr
      common/mtrstep/fdiff,mtr
      if(fdiff.eq.0d0) room=now
      maroom=room
      end
