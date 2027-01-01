      subroutine oktax77(d,c,statax,law,hloss,rounded,nofile)
c 2024 xyz,ded from 
c https://answerconnect.cch.com/standalone_document/c9ae837a5ca34049b2e1093dd6ef3f20/201-295-oklahoma-tax-commission-mef-electronic-return-filing-guide-for-software-developers                              
c 2024 sale,ymax guessed
      implicit double precision (A-H,O-Z)   
      logical nofile,whole
      parameter(last=2025,las=1)
      common/mrhc/mrh
      common/alodc/odused
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/times/z,p,txrate,h                                                 
      common/comexe/isexe,agevars,depvars,ispuf
       common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255),ded(2,2007:last)                          
      double precision fedtax, five, mill
      integer sep                                                               
      logical in,isexe,agevars,depvars,ispuf
      dimension                                                                 
     & tabs79(2,18),tabm79(2,18),                                               
     & tabs77(2,7) ,tabh77(2,7) ,tabm77(2,7),                                   
     & tss90(2,8)  ,tmm90(2,8)  ,                                               
     & tss99(2,8)  ,tmm99(2,8)  ,                                               
     & tabs88(2,11),tabm88(2,11),                                               
     & tabs90(2,11),tabm90(2,11),                                               
     & ymax(1977:last),  sale(1999:last,2)                                      
      dimension tss02(2,8),tmm02(2,8),tss04(2,8),tmm04(2,8)
      dimension tss06(2,8),tmm06(2,8),tss07(2,7),tmm07(2,7)
      dimension tss08(2,7),tmm08(2,7),tss12(2,7),tmm12(2,7)
      dimension tss14(2,6),tmm14(2,6),tss16(2,6),tmm16(2,6)
      dimension tss22(2,6),tmm22(2,6),tss24(2,6),tmm24(2,6)
      namelist/ok37/chcr,chtax,fctc,fagi,perc,chcare
     &,hhy,bloss,gcred
c "oklahoma standard deduction"  from schedule 511-e                                                       
      data ded/                                                                 
     7 4125.d0, 2750.d0, 4875.d0, 3250.d0, 6375.d0, 4250.d0,
     & 8400.d0, 5700.d0, 8500.d0, 5800.d0, 8700.d0, 5950.d0,                                                
     3 8950.d0, 6100.d0, 9100.d0, 6200.d0, 9250.d0, 6300.d0,                                                
     6 9300.d0, 6300.d0, 9350.d0, 6350.d0, 9350.d0, 6350.d0,                                                
     9 9350.d0, 6350.d0, 9350.d0, 6350.d0, 9350.d0, 6350.d0,
     2 9350.d0, 6350.d0, 9350.d0, 6350.d0, 9350.d0, 6350.d0,
     5 las*9350.d0, las*6350.d0/
 
c "household limit is increased to" instructions 511-pkt
      data sale/                                                                
     1     15000.d0,  20000.d0,  20000.d0,  15000.d0, 12000.d0,
     1     15000.d0,20*20000.d0, las*20000.d0,                                                
     2     30000.d0,2*50000.d0, 30000.d0,   12000.d0, 30000.d0,
     2  20*50000.d0,las*50000.d0/                                                            
      data tabs77/                                                              
     &     1000.d0, .5d0, 2500.d0, 1.d0, 3750.d0, 2.d0,                         
     &     5000.d0, 3.d0, 6250.d0, 4.d0, 7500.d0, 5.d0,                         
     &        1.e20,6.d0/                                                       
      data tabh77/                                                              
     &     1500.0d0, .5d0, 3750.0d0, 1.0d0, 5625.0d0, 2.0d0,                    
     &     7500.0d0,3.0d0, 9375.0d0, 4.0d0,11250.0d0, 5.0d0,                    
     &        1.e20,6.0d0/                                                      
      data tabm77/                                                              
     &     2000.0d0, .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                    
     &    10000.0d0,3.0d0,12500.0d0, 4.0d0,15000.0d0, 5.0d0,                    
     &        1.e20,6.0d0/                                                      
      data tabs79/                                                              
     &     1000.0d0,  .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,                   
     &     5000.0d0, 3.0d0, 6250.0d0, 4.0d0, 7500.0d0, 5.0d0,                   
     &     9250.0d0, 6.0d0,11250.0d0, 7.0d0,13250.0d0, 8.0d0,                   
     &    15250.0d0, 9.0d0,17500.0d0,10.0d0,21000.0d0,11.0d0,                   
     &    27000.0d0,12.0d0,33000.0d0,13.0d0,39000.0d0,14.0d0,                   
     &    43000.0d0,15.0d0,49000.0d0,16.0d0,    1.e20,17.0d0/                   
      data tabm79/                                                              
     &     2000.0d0,  .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                   
     &     9000.0d0, 3.0d0,10500.0d0, 4.0d0,12000.0d0, 5.0d0,                   
     &    13500.0d0, 6.0d0,15000.0d0, 7.0d0,17000.0d0, 8.0d0,                   
     &    23000.0d0, 9.0d0,29000.0d0,10.0d0,38000.0d0,11.0d0,                   
     &    48000.0d0,12.0d0,58000.0d0,13.0d0,69000.0d0,14.0d0,                   
     &    81000.0d0,15.0d0,94000.0d0,16.0d0,    1.e20,17.0d0/                   
      data tabs88/                                                              
     &     1000.0d0,  .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,                   
     &     5000.0d0, 3.0d0, 6250.0d0, 4.0d0, 7500.0d0, 5.0d0,                   
     &     9250.0d0, 6.0d0,11250.0d0, 7.0d0,13250.0d0, 8.0d0,                   
     &    15250.0d0, 9.0d0,    1.e20,10.0d0/                                    
      data tabm88/                                                              
     &     2000.0d0,  .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                   
     &     9000.0d0, 3.0d0,10500.0d0, 4.0d0,12000.0d0, 5.0d0,                   
     &    13500.0d0, 6.0d0,15000.0d0, 7.0d0,17000.0d0, 8.0d0,                   
     &    23000.0d0, 9.0d0,    1.e20,10.0d0/                                    
      data tabs90/                                                              
     &     1000.0d0,  .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,                   
     &     4900.0d0, 3.0d0, 6100.0d0, 4.0d0, 7500.0d0, 5.0d0,                   
     &     9000.0d0, 6.0d0,10500.0d0, 7.0d0,12500.0d0, 8.0d0,                   
     &    16000.0d0, 9.0d0,    1.e20,10.0d0/                                    
      data tabm90/                                                              
     &     2000.0d0,  .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                   
     &     8900.0d0, 3.0d0,10400.0d0, 4.0d0,12000.0d0, 5.0d0,                   
     &    13250.0d0, 6.0d0,15000.0d0, 7.0d0,18000.0d0, 8.0d0,                   
     &    24000.0d0, 9.0d0,    1.e20,10.0d0/                                    
      data tss90/                                                               
     &     1000.0d0, .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,                    
     &     4900.0d0,3.0d0, 6200.0d0, 4.0d0, 7700.0d0, 5.0d0,                    
     &    10000.0d0,6.0d0,    1.e20, 7.0d0/                                     
      data tmm90/                                                               
     &     2000.0d0, .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                    
     &     9800.0d0,3.0d0,12200.0d0, 4.0d0,15000.0d0, 5.0d0,                    
     &    21000.0d0,6.0d0,    1.e20, 7.0d0/                                     
      data tss99/                                                               
     &     1000.0d0, .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,                    
     &     4900.0d0,3.0d0, 6200.0d0, 4.0d0, 7700.0d0, 5.0d0,                    
     &    10000.0d0,6.0d0,    1.e20, 6.75d0/                                    
      data tmm99/                                                               
     &     2000.0d0, .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                    
     &     9800.0d0,3.0d0,12200.0d0, 4.0d0,15000.0d0, 5.0d0,                    
     &    21000.0d0,6.0d0,    1.e20, 6.75d0/                                    
c Form 511 rates. Each name ends in its table's first year.
c The top rate is 7% in 2002-03 and 6.65% in 2004-05 (method 1),
c 6.25% in 2006, 5.65% in 2007 and 5.5% in 2008-11.
      data tss02/
     &     1000.0d0, .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,                    
     &     4900.0d0,3.0d0, 6200.0d0, 4.0d0, 7700.0d0, 5.0d0,                    
     &    10000.0d0,6.0d0,    1.e20,7.0d0/                                      
      data tmm02/
     &     2000.0d0,  .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                   
     &     9800.0d0, 3.0d0,12200.0d0, 4.0d0,15000.0d0, 5.0d0,                   
     &    21000.0d0, 6.0d0,    1.e20, 7.0d0/                                    
      data tss04/
     &     1000.0d0, .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,                    
     &     4900.0d0,3.0d0, 6200.0d0, 4.0d0, 7700.0d0, 5.0d0,                    
     &    10000.0d0,6.0d0,    1.e20, 6.65d0/                                    
      data tmm04/
     &     2000.0d0, .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                    
     &     9800.0d0,3.0d0,12200.0d0, 4.0d0,15000.0d0, 5.0d0,                    
     &    21000.0d0,6.0d0,    1.e20, 6.65d0/                                    
      data tss06/
     &     1000.0d0,  .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,
     &     4900.0d0, 3.0d0, 7200.0d0, 4.0d0, 8700.0d0, 5.0d0,
     &    10500.0d0, 6.0d0,    1.e20, 6.25d0/
      data tmm06/
     &     2000.0d0,  .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,
     &     9800.0d0, 3.0d0,12200.0d0, 4.0d0,15000.0d0, 5.0d0,
     &    21000.0d0, 6.0d0,    1.e20, 6.25d0/
      data tss07/
     &     1000.0d0, .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,                    
     &     4900.0d0,3.0d0, 7200.0d0, 4.0d0, 8700.0d0, 5.0d0,                    
     &        1.e20,5.65d0/                                                     
      data tmm07/
     &     2000.0d0,  .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                   
     &     9800.0d0, 3.0d0,12200.0d0, 4.0d0,15000.0d0, 5.0d0,                   
     &        1.e20, 5.65d0/                                                    
      data tss08/
     &     1000.0d0, .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,                    
     &     4900.0d0,3.0d0, 7200.0d0, 4.0d0, 8700.0d0, 5.0d0,                    
     &        1.e20,5.5d0/                                                      
      data tmm08/
     &     2000.0d0, .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                    
     &     9800.0d0,3.0d0,12200.0d0, 4.0d0,15000.0d0, 5.0d0,                    
     &        1.e20,5.5d0/                                                      
      data tss12/                                                               
     &     1000.0d0, .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.0d0,                    
     &     4900.0d0,3.0d0, 7200.0d0, 4.0d0, 8700.0d0, 5.0d0,                    
     &        1.e20,5.25d0/
      data tss16/
     &     1000.0d0, .5d0, 2500.0d0, 1.0d0, 3750.0d0, 2.d0,
     &     4900.0d0,3.0d0, 7200.0d0, 4.0d0,    1.e20, 5.d0/                                                     
      data tmm12/                                                               
     &     2000.0d0, .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.0d0,                    
     &     9800.0d0,3.0d0,12200.0d0, 4.0d0,15000.0d0, 5.0d0,                    
     &        1.e20,5.25d0/                                                     
      data tmm16/
     &     2000.0d0, .5d0, 5000.0d0, 1.0d0, 7500.0d0, 2.d0,
     &     9800.0d0,3.0d0,12200.0d0, 4.0d0,    1.e20, 5.d0/
      data tss14 /1000.d0,  .5d0, 2500.d0,  1.d0, 3750.d0,  2.d0,
     &            4900.d0,  3.d0, 7200.d0,  4.d0, 1.e20,    5.d0/
      data tmm14 /2000.d0,  .5d0, 5000.d0,  1.d0, 7500.d0,  2.d0,
     &            9800.d0,  3.d0,12200.d0,  4.d0,   1.e20,  5.d0/
      data tss22 /1000.d0, .25d0, 2500.d0, .75d0, 3750.d0,1.75d0,
     &            4900.d0,2.75d0, 7200.d0,3.75d0,   1.e20,4.75d0/
      data tmm22 /2000.d0, .25d0, 5000.d0, .75d0, 7500.d0,1.75d0,
     &            9800.d0,2.75d0,12200.d0,3.75d0,   1.e20,4.75d0/ 
      data tss24 /1000.d0, .25d0, 2500.d0, .75d0, 3750.d0,1.75d0,
     &            4900.d0,2.75d0, 7200.d0,3.75d0,   1.d20,4.75d0/
      data tmm24 /2000.d0, .25d0, 5000.d0, .75d0, 7500.d0,1.75d0,
     &            9800.d0,2.75d0,14400.d0,3.75d0,  1.e20,4.75d0/ 
      data ymax/                                                                
     & 3*6600.0d0, 4*7200.0d0, 5*8500.0d0, 8*10000.0d0,27*12000.0d0,
     4 12000d0,las*12000.d0/          
      mst = int(d(2))                                                        
c Form 511 rounds federal AGI to whole dollars.
      flate=stflate(d)
      base=cleanfagi(d,c)
      fagi=wcent(base,d)
      whole=law.eq.2021.and.int(extnd(88)).gt.0
      if(int(extnd(88)).gt.0.and..not.whole) fagi=wdollar(base,d)
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     

c     AGI                                                                       
c The exclusion to add back is the federal year's.
      agi=c(2)+divexc(d,c,int(d(101)))
      if(law.ge.2017) agi = agi - d(22)                                      
c Comments for interest and dividend deduction are given after                  
c testing Taxcut and DC test                                                    
c      if(law.le.1987) then                                                     
c          agi=agi-twn(d(12)+d(14),0.0d0,100*d(7))                     
c      elseif(law.ge.1988) then                                                 
c          agi=agi-twn(d(14),0.0d0,100*d(7))                              
c      endif                                                                    
      if(law.ge.1978)agi=agi-min(100.*d(7),d(65))                         
      if(law.ge.1981.and.law.le.1986)agi=agi-c(81)                         
c Social Security Benefits are not taxable Oklahoma                             
      if(law.ge.1985)agi=agi-c(79)                                         

c Private Pension/Retirement exclusion                                          
      pended=0d0
      penmax = 0.
      penlim = 1d20                                                          
      pension=d(20)+d(72)
      if(pension.gt.0) then 
         if(in(law,1977,1996)) then
            penmax=2200
         elseif(law.eq.1997) then
            penmax=1100
         elseif(law.eq.1998) then
            penmax=2200
         elseif(law.eq.1999) then 
            penmax=3300
         elseif(law.eq.2000) then 
            penmax=4400
         elseif(in(law,2001,2004)) then 
            penmax=5500
         elseif(law.eq.2005) then 
            penmax=7500
         elseif(law.eq.2006) then 
            penmax=10000
         elseif(law.eq.2007) then 
            penmax=10000
            penlim=50000
         elseif(law.eq.2008) then 
            penmax=10000
            penlim=62500
         elseif(law.eq.2009) then 
            penmax=10000
            penlim=100000
         elseif(law.ge.2010) then 
            penmax=10000
         endif
c 68 O.S. 2358(E)(14) and Schedule 511-A line 6. Through 2004 only
c a filer of 65 or over qualifies. An age of zero counts as under
c 65. For 1977-96 only the dependent's rule is applied here,
c OAC 710:50-15-49(d).
         if(in(law,1997,2004).or.
     &      (law.le.1996.and.d(105).gt.0d0)) then
            penlim=25000d0
            if(d(9).eq.0d0) penmax=0d0
         elseif(in(law,2005,2006)) then
            penlim=37500d0
         endif
c Double the limit for joint returns and surviving spouses. A
c dependent uses the single ceiling.
c https://oksenate.gov/sites/default/files/2019-12/sb881_enr.pdf#page=28
         if(in(law,1997,2009).and.mst.eq.4.and.
     &      mstsurv(mst).eq.5) then
            penlim=2*penlim
         elseif(d(105).eq.0d0) then
            penlim=penlim*d(7)
         endif
c The income limits are inclusive. divexc restores the CSV
c dividend marker even if the federal calculation excluded it.
         penagi=agi
         if(.not.ispuf) penagi=penagi-.001d0
         tol=childtol(d,c,law,.false.,abs(agi-c(2)))
         if(penmax.gt.0d0.and.penagi-penlim.le.tol) then
c 68 O.S. 2358(E)(14)(a): before 2005 the exclusion is for an
c "individual sixty-five (65) years of age or older"; from 2005 for
c any "individual", no age test. Who owns the household pension is a
c convention: give it to a spouse 55+ when the other is under 55, as
c oktax22 and splitagi. In 1997-2004 give it to the spouse of 65 or
c over, the only one who can exclude it. Through 1996 keep 62.
            if(law.ge.2005) then
               call penalloc(d,pension,55,pent,pens)
            elseif(law.ge.1997) then
               call penalloc(d,pension,65,pent,pens)
            else
               call penalloc(d,pension,62,pent,pens)
            endif
            pendedt=min(penmax,pent)
            pendeds=min(penmax,pens)
            pended=pendedt+pendeds
            agi = max(agi-pended,0.0d0)
         endif                                              
      endif
                                                                     
      if(whole) call oklines(d,c,pended,base,fagi,agi,share)
c 2005+ capital gain deduction
c      if(law.ge.2005) agi = agi - max(0.0d0,c(6))                         
c 2009 unemployment compensation is taxed in full                               
      if(law.eq.2009) agi = agi - c(78) + d(82)                         
c Exemptions                                                                    
      if(law.le.1981) then                                                      
          exemp=(d(7)+d(8)+d(9)+d(10))*750.d0                       
       elseif(law.ge.1982.and.law.le.1986) then                                 
          exemp=(d(7)+d(8)+d(9)+d(10))*1000.d0                      
       elseif(law.ge.1987) then                                                 
          exemp=(d(7)+d(8)+d(10))*1000.d0                              
          old=0.                                                                
          if((mst.eq.2.or.mst.eq.3.or.mst.eq.5.or.mst.eq.6).and.                
     &      fagi.le.25000.d0/sep) old=1.
          if(mst.eq.1.and.fagi.le.15000) old=1.
          if((mst.eq.4.or.mst.eq.7).and.fagi.le.19000)old=1.
          exemp = exemp + (d(9)*old*1000.d0)                                 
      endif                                                                     
      if(d(105).gt.0.d0) exemp = 0.d0                                        

c Federal Tax deduction                                                         
      fedtax=0.                                                                 
      if(law.le.1978) then                                                      
          five=max(0.0d0,c(1)-500.)                                        
          if(five.gt.0.) then                                                   
             fedtax=500. + (five*.05)                                           
          else                                                                  
             fedtax=max(0.0d0,c(52))                                       
          endif                                                                 
          fedtax=min(fedtax,1700.0d0)                                           
      elseif(law.ge.1979.and.law.le.2005) then                                  
c          fedtax=max(0.0d0,c(52)-c(175)+d(34))                    
           fedtax = max(0.0d0,c(1))                                        
      endif                                                                     
c     Deductions                                                                
      if(law.le.2005) then                                                      
        stded=twn(.15*agi,1000.d0/sep,2000.d0/sep)                              
      elseif(law.eq.2006) then                                                  
        if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                               
          stded = 2000.                                                         
        else                                                                    
          stded = 3000.                                                         
        endif                                                                   
      elseif(law.ge.2007) then                                                  
c Form 511 gives survivors the joint deduction for one filer.
        if(mst.eq.4.and.mstsurv(mst).eq.5) then
          stded = 2*ded(2,law)
        elseif(mst.eq.4.or.mst.eq.7) then
          stded = ded(1,law)                                                    
        elseif(d(105).gt.0.d0) then
c Form 511, line 10: dependents get the full single deduction.
          stded = ded(2,law)
        else                                                                    
          stded = ded(2,law)*d(7)                                            
        endif                                                                   
      endif
      perc1 = 1.                                                                
      perc2 = 1.                                                                
c New in 2006: a second tax table has been eliminated                           
      if(law.le.2005) then                                                      
        xitded = (c(30)-c(34))*c(26)                             
        deduc=max(xitded,stded)                                                 
        taxya=max(0.0d0,agi-perc1*(deduc+exemp))                                
        if(nofile) taxya=0d0
        if(c(2).gt.0) perc2 = min(1.0d0,max(0.0d0,agi/c(2)))          
        taxyb=max(0.0d0,taxya-perc2*fedtax)                                     
        if(law.le.1978) then                                                    
          taxinc=taxyb                                                          
          if(mst.eq.2.or.mst.eq.5) then                                         
              call look(tabm77,taxyb,7,n,statax,1.0d00,0.0d0,rt,d)           
            elseif(mst.eq.4.or.mst.eq.7) then                                   
              call look(tabh77,taxyb,7,n,statax,1.0d00,0.0d0,rt,d)           
            else                                                                
              call look(tabs77,taxyb,7,n,statax,1.0d00,0.0d0,rt,d)           
          endif                                                                 
        elseif(law.ge.1979.and.law.le.1987) then                                
          if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                             
              call look(tabs77,taxya,7,n,stax1,1.0d00,0.0d0,rt,d)            
              call look(tabs79,taxyb,18,n,stax2,1.0d00,0.0d0,rt2,d)          
          else                                                                  
              call look(tabm77,taxya,7,n,stax1,1.0d00,0.0d0,rt,d)            
              call look(tabm79,taxyb,18,n,stax2,1.0d00,0.0d0,rt2,d)          
          endif                                                                 
          if(stax2.lt.stax1) then                                               
            statax = stax2                                                      
            taxinc=taxyb                                                        
            rt=rt2                                                              
          else                                                                  
            taxinc=taxya                                                        
            statax = stax1                                                      
          endif                                                                 
        elseif(law.ge.1988.and.law.le.1989) then                                
          if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                             
              call look(tabs77,taxya,7,n,stax1,1.0d00,0.0d0,rt,d)            
              call look(tabs88,taxyb,11,n,stax2,1.0d00,0.0d0,rt2,d)          
          else                                                                  
              call look(tabm77,taxya,7,n,stax1,1.0d00,0.0d0,rt,d)            
              call look(tabm88,taxyb,11,n,stax2,1.0d00,0.0d0,rt2,d)          
          endif                                                                 
          if(stax2.lt.stax1) then                                               
            statax = stax2                                                      
            taxinc=taxyb                                                        
            rt=rt2                                                              
          else                                                                  
            taxinc=taxya                                                        
            statax = stax1                                                      
          endif                                                                 
        else                                                                    
          if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                             
              if(law.le.1998) then                                              
                 call look(tss90,taxya,8,n,stax1,1.0d00,0.0d0,rt,d)          
              elseif(law.le.2001) then
                 call look(tss99,taxya,8,n,stax1,1.0d00,0.0d0,rt,d)
              elseif(law.le.2003) then
                 call look(tss02,taxya,8,n,stax1,1.0d00,0.0d0,rt,d)
              elseif(law.le.2005) then
                 call look(tss04,taxya,8,n,stax1,1.0d00,0.0d0,rt,d)
              endif                                                             
              call look(tabs90,taxyb,11,n,stax2,1.0d00,0.0d0,rt2,d)          
          else                                                                  
              if(law.le.1998) then                                              
                 call look(tmm90,taxya,8,n,stax1,1.0d00,0.0d0,rt,d)          
              else if(law.le.2001) then
                 call look(tmm99,taxya,8,n,stax1,1.0d00,0.0d0,rt,d)
              else if(law.le.2003) then
                 call look(tmm02,taxya,8,n,stax1,1.0d00,0.0d0,rt,d)
              else if(law.le.2005) then
                 call look(tmm04,taxya,8,n,stax1,1.0d00,0.0d0,rt,d)
              endif                                                             
              call look(tabm90,taxyb,11,n,stax2,1.0d00,0.0d0,rt2,d)          
          endif                                                                 
          if(stax2.lt.stax1) then                                               
              rt=rt2                                                            
              taxinc=taxyb                                                      
              statax = stax2                                                    
          else                                                                  
              taxinc=taxya                                                      
              statax = stax1                                                    
          endif                                                                 
        endif                                                                   
      else if (law.ge.2006) then                                                
       xitded = c(24)                                                      
       if(law.le.2015) then
          deduc = max(stded,xitded)
c Form 511 line 10. A dependent who itemizes federally must use
c those items even when below the single standard deduction.
          if(law.ge.2007.and.d(105).gt.0d0.and.c(26).gt.0d0)
     &       deduc=xitded
       elseif(c(26).gt.0d0) then
c Follow federal itemization even when the deduction is zero.
          if(law.ge.2018) then
             xitded=okitems(d,c)
          elseif(c(30).gt.0d0.and.d(50).gt.0d0) then
c 2016-17 Form 511 line 10B, before the Schedule A SALT limit.
             xitded=max(0d0,xitded-(d(50)-d(50)*c(34)/c(30)))
          endif
          deduc=xitded
       else
          deduc=stded
       endif
       taxinc = 0.                                                              
       if(c(2).gt.0) taxinc=max(0.0d0,agi-deduc-exemp)
       if(nofile) taxinc=0d0
       if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                                
        if(law.eq.2006)then                                                     
         call look(tss06,taxinc,8,n,statax,1.0d0,0.0d0,rt,d)
        else if(law.eq.2007) then                                               
         call look(tss07,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)                 
        else if(law.ge.2008.and.law.le.2011) then
         call look(tss08,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)
        else if(law.ge.2012.and.law.le.2015) then                               
         call look(tss12,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)                 
        else if(law.ge.2014.and.law.le.2015) then                                               
         call look(tss14,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)
        else if(in(law,2016,2021)) then
         call look(tss16,taxinc,6,n,statax,1.d0,0.d0,rt,d)                 
        else if(in(law,2022,2023)) then
         call look(tss22,taxinc,6,n,statax,1.d0,0.d0,rt,d)
        else if(law.ge.2024) then
         call look(tss24,taxinc,6,n,statax,1.d0,0.d0,rt,d)
        endif                                                                   
       else                                                                     
        if(law.eq.2006)then                                                     
         call look(tmm06,taxinc,8,n,statax,1.0d0,0.0d0,rt,d)
        else if(law.eq.2007) then                                               
         call look(tmm07,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)                 
        else if(law.ge.2008.and.law.le.2011) then
         call look(tmm08,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)
        else if(law.ge.2012.and.law.le.2015) then                               
         call look(tmm12,taxinc,7,n,statax,1.0d0,0.0d0,rt,d)                 
        else if(law.ge.2014.and.law.le.2015) then                                               
         call look(tmm14,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)
        else if(in(law,2016,2021)) then 
         call look(tmm16,taxinc,6,n,statax,1.0d0,0.0d0,rt,d)
        else if (in(law,2022,2023)) then
         call look(tmm22,taxinc,6,n,statax,1.0d0,0.0d0,rt,d) 
        else if(law.ge.2024) then                
         call look(tmm24,taxinc,6,n,statax,1.0d0,0.0d0,rt,d) 
        endif                                                                   
       endif                                                                    
      endif                                                                     
      taxbc=statax

c Credits                                                                       
c Child Care Credit   2008+(child care/child tax credit)                        
c chcare the credit for child care expenses (CDCC) allowed by the IRS
c IRS CDCC is fully refundable in 2021
c chtax the child tax credit (CTC) allowed by the IRS
c IRS CTC is fully refundable in 2021
      chcr=0.                                                                   
      chtax=c(81)
      fctc=c(81)+c(93)
      if(law.le.2007) then
         chcr=.2*perc2*min(c(53),max(0.0d0,c(52)-d(34)))
      else if(law.ge.2008.and.fagi.le.100000.and.
     &        fagi.gt.0.and.agi.ge.0)then
         if(whole) then
            perc=share
         else
            perc=min(1.d0,agi/c(2))
         endif
         if(law.ne.2021) then
            chcare = min(c(53),max(0.0d0,c(52)-d(34)))
            chtax = fctc
         else
            chcare = c(53)
            chtax = c(93)
c Section 24(h)(4) adds the allowed nonrefundable amount.
c Option 79 can pair Oklahoma 2021 with another federal year.
            if(d(101).eq.2021d0) chtax = chtax + odused
         endif
         chcr = max(.2*chcare,.05*chtax)*perc
      endif
      
c Solar Energy Credit                                                           
c what about solar energy credit?                                               
c only one Form 508 for 1995 and instrcns for this credit in the booklet 1990.  
      ecred = 0.                                                                
      if(law.le.1994) then                                                      
        ecred = min(3500.0d0,.35*d(38))                                      
      elseif(law.ge.1995) then                                                  
        ecred = min(7500.0d0,.3*min(25000.0d0,d(38)))                        
      endif                                                                     
c Form 511 line 16 and Schedule 511-G use the allowed federal
c credit through 2021, including the 2021 childless expansion.
      earncr=0d0
      if(whole) then
c Schedule 511-G lines 1, 2 and 4. Line 3 keeps the full ratio.
         earncr=wdollar(c(59),d)
         earncr=wdollar(.05d0*earncr,d)
         earncr=wdollar(earncr*share,d)
      elseif(law.ge.2002.and.c(2).gt.0d0) then
         earncr=.05d0*c(59)*agi/c(2)
      endif
c Form 511 packets: whoever needn't file takes the full 5%, without
c the schedule that prorates it (2002 p. 4, 2003-15 p. 5, step 3).
      if(nofile.and.in(law,2002,2015)) earncr=.05d0*c(59)
c  Credit for property tax relief                                               
      pcred=0.                                                                  
c Form 538-H counts current refundable EIC from 2013.
c In 2016-21 the Oklahoma credit only reduced tax.
      eic=c(59)
      if(in(law,2013,2015)) then
         eic=eic+earncr
         if(rounded.ge.0d0) rounded=rounded+anint(rndup(eic*flate))
      endif
c hy includes the dividend marker.
      mill=merge(0d0,.001d0,ispuf)/flate
      hhy=max(0d0,hy+eic-mill+hloss)
      tested=wcent(hhy,d)
      if(int(extnd(88)).gt.0) tested=wdollar(hhy,d)
c If the two credits together reach a dollar after rounding,
c keep any denial by the existing test. In projected years
c that test combines nominal hy with the deflated federal EIC.
      if(whole) then
         tested=rounded
         hhy=rounded
      elseif(rounded.ge.0d0) then
         if(wdollar(c(59)+earncr,d).eq.0d0) tested=0d0
         tested=max(rounded,tested)
c The line sum already counts other income. Use it for line 16.
         if(law.ge.1997.and.d(21).gt.0d0) hhy=rounded
         if(in(law,2013,2015).and.earncr.gt.0d0) hhy=rounded
      elseif(law.ge.1997.and.d(21).gt.0d0) then
c 68 O.S. 2904 counts income of every type, alimony too. It enters
c both the limit and the 1% calculation.
         tested=wcent(hhy+d(21),d)
         if(int(extnd(88)).gt.0) tested=wdollar(hhy+d(21),d)
         hhy=tested
      endif
c Form 538-H uses property taxes paid above 1% of income.
      if(tested.le.ymax(law).and.
     &   (d(9).gt.0.or.d(10).gt.0))
     &   pcred=max(0d0,min(max(0.0d0,d51-.01*hhy),200.0d0))
c Protect half cents in the credit after subtracting the 1%.
      if(pcred.gt.0d0.and.((law.ge.1997.and.d(21).gt.0d0)
     &   .or.(in(law,2013,2015).and.earncr.gt.0d0)))
     &   pcred=min(200d0,rndup(pcred))
c Form 538-S sales tax relief.
      scred = 0.
      mill=min(agimill(int(d(101))),max(0d0,c(4)))
      num = 1
      if(d(8).gt.0.or.d(9).gt.0.or.d(10).gt.0) num = 2
      call okincome(d,c,law,1d0,mill,earncr,bloss,hhy)
      if(law.ge.1990) then
         cap=12000d0
         if(law.ge.1999) cap=sale(law,num)
         if(hhy.le.cap) scred=40d0*(d(7)+d(8))
      endif
      if(d(105).gt.0.d0) scred = 0.d0                                        
      credit = chcr + ecred + pcred + scred +earncr                             
      if(law.le.2015.or.law.ge.2022) then                                                      
        statax = max(0.0d0,statax-chcr-ecred)-pcred-scred-earncr                
      else                                                                      
c 2016-2021 earncr is non-refundable                                                
        statax = max(0.0d0,statax-chcr-ecred-earncr)-pcred-scred               
      endif                                                                     
      if(int(extnd(30)).eq.137) write(*,ok37)
      return                                                                    
      end                                                                       

c Schedule 511-D, 2018 onward. Remove only the sales or income
c tax included in federal Schedule A line 5e. Allocate the allowed
c total to lines 5b and 5c first.
      double precision function okitems(d,c)
      implicit double precision (a-h,o-z)
      dimension d(255),c(255)
      tax5a=c(215)
c Option 79 can pair Oklahoma with a pre-2018 federal Schedule A
c whose line 5 already excludes property tax.
      if(d(101).ge.2018d0) tax5a=tax5a-d(51)-d(54)
c Lines 3-11. Medical expenses and gifts are outside the cap.
      adjusted=max(0d0,c(24)-max(0d0,tax5a))
      okitems=min(adjusted,17000d0+c(20)+c(23))
      end

c Form 511 line 1 and Schedule 511-A use the same federal lines.
      subroutine oklines(d,c,pended,base,fagi,agi,share)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      ss=c(79)
      off=agimill(int(d(101)))/stflate(d)
      fagi=fedlines(d,c,base,ss,off)
      base=fagi
      taken=wdollar(ss,d)+wdollar(pended,d)+wdollar(d(22),d)
     &     +wdollar(min(100d0*d(7),d(65)),d)
c Option 79 can select a federal year with a dividend exclusion.
      agi=base+wdollar(divexc(d,c,int(d(101))),d)-taken
      if(d(20)+d(72).gt.0d0) agi=max(0d0,agi)
c No subtraction leaves the credit intact even at zero AGI.
      share=merge(1d0,0d0,taken.eq.0d0)
      if(base.gt.0d0) share=max(0d0,min(1d0,(base-taken)/base))
      end

      subroutine okincome(d,c,law,flate,mill,earncr,bloss,hhy)
c Form 538-S. Gross receipts are unavailable. Floor reported
c profits separately so a loss cannot offset another activity
c or the other spouse's profit. Restore only losses in AGI.
      implicit double precision(a-h,o-z)
      double precision d(255),c(255),v(255),mill,lines(10)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      v=d
c Before 1987 AGI includes S corporations separately from c(8).
      sched=c(8)
      if(d(101).ge.1987d0) then
         if(extnd(86).gt.0d0) v(213)=0d0
         sched=sched-v(213)
      endif
      bloss=max(0d0,v(216)-v(17))+max(0d0,-v(216))
     &      +sum(max(0d0,-v(211:215)))+max(0d0,-sched)
     &      +max(0d0,-c(6))
c Form 461 has already restored the disallowed loss.
      if(d(101).ge.2021d0) bloss=max(0d0,bloss-c(226))

c Form 538-S tests gross household income before non-deferred
c adjustments (SE tax deduction, 2020 line 10b cash charity c(235),
c etc.). Deferred IRA/Keogh contributions stay excluded.
      adjadd=max(0d0,c(17)+c(235)-c(12)-c(14))
c 68 O.S. 5012 counts the gross amount of every income, and the
c form takes no negative amounts. Add back alimony paid (negative
c nonprop), as the filing test does.
      hhy=(c(2)-mill)+bloss+adjadd+(c(84)-c(79))+d(41)
      if(law.ge.1997.and.int(d(101)+extnd(79)).le.2025) then
         hhy=hhy-min(0d0,v(21))
         v(21)=max(0d0,v(21))
      endif
c Line 8 includes excluded benefits.
      ui=c(78)
      if((law.eq.2009.or.law.eq.2020).and.d(101).eq.law) then
         ui=d(82)
         hhy=hhy+(ui-c(78))
      endif
c Through 2012 prior-year or advance EIC comes via transfers.
c Later forms use current credits as a proxy for receipts.
      eic=0d0
      if(law.ge.2013) then
         hhy=hhy+c(59)+earncr
         eic=c(59)+earncr
      endif
      if(int(extnd(88)).le.0) then
         hhy=anint(100d0*hhy)/100d0
         return
      endif

c Form 538-S. Gains and S corporation income share a line.
      lines(8)=max(0d0,c(6))+max(0d0,v(213))
      if(law.le.2000) then
c Use the 1999 layout for 1990-98 (forms unavailable).
c In 1999-2000 royalties go with wages and partnerships, estates
c and trusts with gains. Otherprop cannot separate these from
c rent, so keep positive sched with business and farm income.
         lines(1)=v(11)+(c(4)-mill) ! Wages and dividends
         lines(2)=v(14)             ! Interest
      else
c 2001 onward. Rentals, royalties, partnerships, estates and
c trusts share the gains line.
         lines(1)=v(11)             ! Wages
         lines(2)=v(14)+(c(4)-mill) ! Interest and dividends
         lines(8)=lines(8)+max(0d0,sched)
      endif
c Both layouts, 1990 onward.
      lines(3)=c(84)                ! Social Security
      lines(4)=v(20)+v(72)          ! Pensions
      lines(5)=ui                   ! Unemployment
      lines(6)=eic                  ! Federal and Oklahoma EIC
      lines(7)=d(41)                ! Public assistance
      lines(9)=v(21)                ! Alimony, other income
c Retain loss and AGI addbacks in the business and farm balance.
      lines(10)=hhy-sum(lines(1:9))
c Line 14 adds whole dollars in the return year. Guard half
c dollars against cancellation, including in the balance.
      lines=lines*flate
      hhy=sum(anint(lines+sign(1d-7,lines)))/flate
      end

      subroutine oktax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      logical nofile
      double precision d(255),c(255),lines(10),mill
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
c Form 538-H counts only positive rental and business income.
c hhincome floors the business total, so restore only losses
c that offset profits within that group. One spouse's
c self-employment loss can't offset the other's profit.
      hloss=max(0d0,d(216)-d(17))+max(0d0,-d(216))
     &     +max(0d0,-d(79))
     &     +min(sum(max(0d0,d(211:215))),
     &          sum(max(0d0,-d(211:215))))
c With option 88 round each line of Form 538-H, then add. No line
c is negative. The limit is $12,000 in 2026 too, so a projected
c year adds its own dollars. Through 2012 the form counts the
c prior year's EIC, which isn't an input: keep the rounded total.
      rounded=-1d0
      if(int(extnd(88)).gt.0.and.law.ge.2013) then
         flate=stflate(d)
         mill=merge(0d0,.001d0,ispuf)/flate
         lines(1)=max(0d0,sum(d(85:86)))             ! Wages
         lines(2)=max(0d0,d(14)+d(12)-mill)          ! Int. and div.
         lines(3)=d(91)                              ! Soc. Security
         lines(4)=d(20)                              ! Pensions
         lines(5)=d(82)                              ! Unemployment
c Add both credits as one line once the refundable EIC is known.
         lines(6)=0d0
         if(law.ge.2016.and.law.le.2021) lines(6)=c(59)
         lines(7)=d(41)                              ! Nontaxable
c Line 11: rent, partnerships and gains, with S corporations as
c in okincome. Line 12: business and farm. Line 13: other.
         lines(8)=max(0d0,d(79))+max(0d0,d(213))
     &           +max(0d0,d(68)+d(70))
         lines(9)=sum(max(0d0,d([211,212,214,215])))
     &           +max(0d0,d(17)-d(216))+max(0d0,d(216))
         lines(10)=max(0d0,d(21))
         rounded=0d0
         do i=1,size(lines)
            rounded=rounded+anint(rndup(lines(i)*flate))
         enddo
      endif
      nofile=belowlimit()
      if(law.le.2021) then
         call oktax77(d,c,statax,law,hloss,rounded,nofile)
      else
         call oktax22(d,c,statax,law,hloss,rounded,nofile)
      endif
      return
      contains
      logical function belowlimit()
c Resident Form 511, Who Must File (1997-2000), then Charts A/B.
c Skip the tax but keep the refund calculation.
      double precision v(255),chart(8,20)
      logical whole
c IRS 1040 Charts A/B: single, joint, head, separate, extra for
c age 65 (single/head, married), dependent floor and increment.
c Survivor = joint less one exemption. In 2001 IRS Chart A gives
c $2,900 for separate returns, printed as $3,800 in Form 511.
c 1997: a dependent with interest has no extra $250.
      data chart/
     & 6800,12200, 8700,2650,1000, 800, 650,  0,
     & 6950,12500, 8950,2700,1050, 850, 700,250,
     & 7050,12700, 9100,2750,1050, 850, 700,250,
     & 7200,12950, 9250,2800,1100, 850, 700,250,
     & 7450,13400, 9550,2900,1100, 900, 750,250,
     & 7700,13850, 9900,3000,1150, 900, 750,250,
     & 7800,15600,10050,3050,1150, 950, 750,250,
     & 7950,15900,10250,3100,1200, 950, 800,250,
     & 8200,16400,10500,3200,1250,1000, 800,250,
     & 8450,16900,10850,3300,1250,1000, 850,300,
     & 8750,17500,11250,3400,1300,1050, 850,300,
     & 8950,17900,11500,3500,1350,1050, 900,300,
     & 9350,18700,12000,3650,1400,1100, 950,300,
     & 9350,18700,12050,3650,1400,1100, 950,300,
     & 9500,19000,12200,3700,1450,1150, 950,300,
     & 9750,19500,12500,3800,1450,1150, 950,300,
     &10000,20000,12850,3900,1500,1200,1000,350,
     &10150,20300,13050,3950,1550,1200,1000,350,
     &10300,20600,13250,4000,1550,1250,1050,350,
     &10350,20700,13350,4050,1550,1250,1050,350/
      belowlimit=.false.
      if(int(d(101))+int(extnd(79)).gt.2025) return
      select case(law)
      case(1997:2016)
         j=law-1996
      case(2017:2025)
         j=0
      case default
         return
      end select
c Gross before adjustments. Like the 2008 rebate, use positive
c profits where receipts are unavailable. Don't net losses.
      v=d
      if(extnd(86).gt.0d0) v(213)=0d0
      profit=max(0d0,v(17)-v(216))+max(0d0,v(216))
     &      +sum(max(0d0,v([211,212,214,215])))
      gross=cleanfagi(d,c)+c(17)-c(6)-c(8)-v(17)
     &     -sum(v([211,212,214,215]))-min(0d0,v(21))
     &     +profit+max(0d0,v(213))+max(0d0,c(8)-v(213))
     &     +max(0d0,v(68))+max(0d0,v(70))
      if(d(101).eq.2020) gross=gross+c(235)
      if(d(101).ge.2021) gross=gross-c(226)
      whole=int(extnd(88)).gt.0
      if(whole) then
         total=wdollar(gross,d)
      else
         total=wcent(gross,d)
      endif
      ms=mstsurv(int(d(2)))
      if(law.ge.2017) then
c Oklahoma's own charts say "exceeds", regardless of age.
         cut=filing(ms,7350.,14700.,10350.,7350.)
         if(ms.eq.5) cut=13700d0
         if(d(105).gt.0d0) cut=6350d0
         belowlimit=total.le.cut
         return
      endif
c IRS Chart C: Schedule SE net earnings of either spouse, or AMT.
      se=.9235d0*max(0d0,v(17)-v(216)+v(211)+v(212),
     &                   v(216)+v(214)+v(215))
      setest=wcent(se,d)
      if(whole) setest=wdollar(se,d)
      if(setest.ge.400d0.or.c(70).gt.0d0) return
      associate(a=>chart(:,j))
      if(d(105).gt.0d0) then
c Chart B and the 1040 dependent worksheet count business losses
c in earned income, unlike gross income. Below $400 net there is
c no SE deduction. Positive nonprop is fellowship income.
         earned=v(11)+max(0d0,v(21))+v(17)
     &         +sum(v([211,212,214,215]))
         wages=wcent(earned,d)
         if(whole) wages=wdollar(earned,d)
         cut=max(a(7),min(a(1)-a(4),wages+a(8)))
c Round the sum too: at the same cent no return is due.
         cut=anint(100d0*(cut+(d(9)+d(10))*a(5)))/100d0
         belowlimit=total.le.cut
      else
         cut=filing(ms,a(1),a(2),a(3),a(4))
         if(ms.eq.5) cut=cut-a(4)
         cut=cut+d(9)*filing(ms,a(5),a(6),a(5),0.)
         belowlimit=total.lt.cut
      endif
      end associate
      end function
      end
      
      subroutine oktax22(d,c,statax,law,hloss,rounded,nofile)
c 2024 xyz,ded from 
c https://answerconnect.cch.com/standalone_document/c9ae837a5ca34049b2e1093dd6ef3f20/201-295-oklahoma-tax-commission-mef-electronic-return-filing-guide-for-software-developers 
      implicit double precision (A-H,O-Z)   
      logical nofile,whole
      double precision eicrow(255)
      parameter(last=2025,las=1)
      common/mrhc/mrh
      common/data51/d51
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/times/z,p,txrate,h                                                 
      common/comexe/isexe,agevars,depvars,ispuf
      namelist/ok37/agi,taxbc,statax,bloss,hhy,chcr,pcred,
     & ctc,taxbref,crednon,gcred,
     & earncr,credref
      dimension d(255),c(255),ded(2,2022:last)                          
      double precision mill
      integer sep                                                               
      logical in,isexe,agevars,depvars,ispuf
      dimension tss(2,6),tmm(2,6)

c "oklahoma standard deduction"  from schedule 511-e                                                       
      data ded/                                                                 
     2 9350.d0,6350.d0,  9350.d0,6350.d0,  9350.d0,6350.d0,
     5 las*9350.d0,las*6350.d0/
 
      data tss/1000.d0, .25d0, 2500.d0, .75d0, 3750.d0,1.75d0,
     &            4900.d0,2.75d0, 7200.d0,3.75d0,   1.e20,4.75d0/
      data tmm/2000.d0, .25d0, 5000.d0, .75d0, 7500.d0,1.75d0,
     &            9800.d0,2.75d0,12200.d0,3.75d0,   1.e20,4.75d0/ 

c 68 O.S. 2355(C)(2) 2024-2025 joint and head of household: 3.75%
c on the next $4,600 above $9,800, so 4.75% starts at $14,400
c (2024 Form 511 p.38: $4,373 plus 0.0475 over $100,000)
      dimension tmh24(2,6)
      data tmh24/2000, .25,  5000, .75,   7500,1.75,
     &           9800,2.75, 14400,3.75,  1.d20,4.75/

      mst = int(d(2))                                                        
c Form 511 rounds federal AGI to whole dollars.
      flate=stflate(d)
      base=cleanfagi(d,c)
      fagi=wcent(base,d)
      whole=int(extnd(88)).gt.0.and.int(d(101))+int(extnd(79))
     &      .le.last
      if(int(extnd(88)).gt.0.and..not.whole) fagi=wdollar(base,d)
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      rt=0.                                                                     

c     AGI                                                                       
      agi=c(2)+divexc(d,c,int(d(101)))-d(22)
     &   -min(100.*d(7),d(65))-c(79)                         

c Private Pension/Retirement exclusion                                          
      pended=0d0
      pension=d(20)+d(72)
      if(pension.gt.0) then 
         penmax=10000
         call penalloc(d,pension,55,pent,pens)
         pendedt=min(penmax,pent)
         pendeds=min(penmax,pens)
         pended=pendedt+pendeds
         agi = max(agi-pended,0.0d0)                                              
      endif
      if(whole) call oklines(d,c,pended,base,fagi,agi,share)
c Exemptions
      exemp=(d(7)+d(8)+d(10))*1000.d0
      old=0.                                                                
      if((mst.eq.2.or.mst.eq.3.or.mst.eq.5.or.mst.eq.6).and.                
     &      fagi.le.25000.d0/sep) old=1.
      if(mst.eq.1.and.fagi.le.15000) old=1.
      if((mst.eq.4.or.mst.eq.7).and.fagi.le.19000)old=1.
      exemp = exemp + (d(9)*old*1000.d0)                                 
      if(d(105).gt.0.d0) exemp = 0.d0                                        

c     Deductions                                                                
c Keep status 4 for the shared rate schedule and age limit.
      if(mst.eq.4.and.mstsurv(mst).eq.5) then
         stded = 2*ded(2,law)
      elseif(mst.eq.4.or.mst.eq.7) then
         stded = ded(1,law)                                                    
      elseif(d(105).gt.0.d0) then
c Form 511, line 10: dependents get the full single deduction.
         stded = ded(2,law)
      else                                                                    
         stded = ded(2,law)*d(7)                                            
      endif                                                                   
      if(c(26).gt.0) then
         xitded=okitems(d,c)
         deduc=xitded
      else
         deduc=stded
         xitded=0
      endif
      taxinc = 0.                                                              
      if(c(2).gt.0) taxinc=max(0.0d0,agi-deduc-exemp)
c With forced itemization, filing for the EIC can cost tax.
      if(nofile.and.int(extnd(51)).ne.2) taxinc=0d0
      if(law.le.2023) then
         if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                                
            call look(tss,taxinc,6,n,statax,1.d0,0.d0,rt,d)
         else                                                                     
            call look(tmm,taxinc,6,n,statax,1.0d0,0.0d0,rt,d) 
         endif
      else
         if(mst.eq.2.or.mst.eq.4) then          
            call look(tmh24,taxinc,6,n,statax,1.d0,0.d0,rt,d)
         else
            call look(tss,taxinc,6,n,statax,1.d0,0.d0,rt,d)
         endif
      endif                                                                     
      taxbc=statax

c Credits                                                                       
c Child Care Credit   2008+(child care/child tax credit)                        
c chcare the credit for child care expenses (CDCC) allowed by the IRS
c IRS CDCC is fully refundable in 2021
c chtax the child tax credit (CTC) allowed by the IRS
c IRS CTC is fully refundable in 2021
      chcr=0.                                                                   
      chtax=c(81)
      fctc=c(81)+c(93)
      if(fagi.le.100000.and.fagi.gt.0.and.agi.ge.0) then
         x2=.2d0*c(53)
         x3=min(fctc,max(0.0d0,c(52)-d(34)-c(53))+c(93))
         x3=fctc
         x4=.05*x3
         x5=max(x2,x4)
         if(whole) then
            x6=share
         else
            x6=min(1.d0,agi/c(2))
         endif
         ctc=x5*x6
         if(chcr.gt.ctc) then 
            ctc=0
         else
            chcr=0 
         endif
      endif
      
c Solar Energy Credit                                                           
c what about solar energy credit?                                               
c only one Form 508 for 1995 and instrcns for this credit in the booklet 1990.  
      ecred = min(7500.0d0,.3*min(25000.0d0,d(38)))                        

c 68 O.S. 2357.43. From 2022 apply the 2020 federal rules,
c including the age test for filers without an EIC child.
      ifedyr=int(d(101))
      call stateeicdata(d,2020,eicrow)
      call eicage(2020,eicrow,eicf)
      earncr=0d0
      if(eicf.gt.0d0) then
         earned=c(255)
         if(d(101).lt.1987d0) earned=c(37)
         nkids=int(eicrow(225))
         call eiccalc(eicrow,c,2020,earned,earncr,rtbs,nkids,nkids,
     &                .false.,.true.,flate,.true.)
c Schedule 511-G limits the credit to Oklahoma's share of AGI.
c Schedule 511-G, lines 1, 2 and 4. Keep the full line 3 ratio.
         if(whole) then
            earncr=wdollar(earncr,d)
            earncr=wdollar(.05d0*earncr,d)
            earncr=wdollar(earncr*share,d)
         else
c Keep projected years on the rounded total and other returns
c on exact amounts without the CSV marker.
            taken=c(2)-agi
            if(int(extnd(88)).gt.0) then
               base=fagi
               taken=wdollar(c(79),d)+wdollar(pended,d)
     &              +wdollar(d(22),d)
     &              +wdollar(min(100d0*d(7),d(65)),d)
            endif
            share=merge(1d0,0d0,taken.eq.0d0)
            if(base.gt.0d0)
     &         share=max(0d0,min(1d0,(base-taken)/base))
            earncr=.05d0*earncr*share
         endif
      endif

c Form 538-S sales tax relief.
      gcred = 0.
      mill=min(agimill(ifedyr)/flate,max(0d0,c(4)))
      num = 1
      if(d(8).gt.0.or.d(9).gt.0.or.d(10).gt.0) num = 2
      call okincome(d,c,law,flate,mill,earncr,bloss,hhy)
      if(num.eq.1) then
         if(hhy.le.20000) gcred = 40.* d(7)
      elseif(num.eq.2) then
         if(hhy.le.50000) gcred = 40.*(d(7)+d(8))
      else
         stop 322
      endif
      if(d(105).gt.0.d0) gcred = 0.d0                                        
c Credits        
      crednon=min(taxbc,chcr+ecred+ctc)
      taxbref=max(0d0,taxbc-crednon)
      if(nofile.and.int(extnd(51)).eq.2) then
c Form 538-S line 9 counts EIC received in the year, including
c Oklahoma EIC. TAXSIM uses current credits to estimate receipts.
c For Form 538-S alone we assume only the federal EIC was received.
c Check again if that could restore sales tax relief.
         relief=gcred
         if(gcred.eq.0d0.and.earncr.gt.0d0.and.d(105).eq.0d0)
     &      then
            call okincome(d,c,law,flate,mill,0d0,bloss,alone)
            if(alone.le.merge(20000d0,50000d0,num.eq.1))
     &         relief=40d0*(d(7)+d(8))
         endif
         if(taxbref-earncr-gcred.ge.-relief) then
            taxinc=0d0
            taxbc=0d0
            rt=tss(2,1)/100d0
            crednon=0d0
            taxbref=0d0
            earncr=0d0
            gcred=relief
         endif
      endif
c Form 538-H counts the EIC actually paid after the election above.
      salesinc=hhy
      pcred=0.
c hy includes the dividend marker.
      mill=merge(0d0,.001d0,ispuf)/flate
      eic=c(59)+earncr
      hhy=max(0d0,hy+eic-mill+hloss)
      tested=wcent(hhy,d)
      if(rounded.ge.0d0) then
         rounded=rounded+anint(rndup(eic*flate))
         tested=wdollar(hhy,d)
      endif
c If the two credits together reach a dollar after rounding,
c keep any denial by the existing test. In projected years
c that test combines nominal hy with the deflated credits.
      if(whole) then
         tested=rounded
         hhy=rounded
      elseif(rounded.ge.0d0) then
         if(wdollar(eic,d).eq.0d0) tested=0d0
         tested=max(rounded,tested)
c The line sum already counts other income. Use it for line 16.
         if(d(21).gt.0d0.and.flate.eq.1d0) hhy=rounded
      elseif(d(21).gt.0d0.and.flate.eq.1d0) then
c Lines 7 and 13 enter both the limit and the 1% calculation. In
c projected years the total mixes current and deflated dollars, so
c other income stays out there.
         hhy=wcent(hhy+d(21),d)
         tested=hhy
      endif
c Form 538-H uses property taxes paid above 1% of income.
      if(tested.le.12000.and.
     &   (d(9).gt.0.or.d(10).gt.0))
     &   pcred=max(0d0,min(max(0.0d0,d51-.01*hhy),200.0d0))
c Protect half cents in the credit after subtracting the 1%.
      if((d(21).gt.0d0.or.earncr.gt.0d0).and.flate.eq.1d0
     &   .and.pcred.gt.0d0)
     &   pcred=min(200d0,rndup(pcred))
      hhy=salesinc
      credref=pcred+gcred+earncr
      credit = crednon+credref                             
      statax=taxbc-credit
      if(int(extnd(30)).eq.137) write(0,ok37)
      return                                                                    
      end                                                                       
