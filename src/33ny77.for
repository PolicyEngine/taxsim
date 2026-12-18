      subroutine nytax23(agi,y,mri,taxbc,tab)
      implicit double precision(a-h,o-z)
      dimension tab(2,9,3)
      real iba
      i=1
      tb=min(y,tab(1,1,mri))*tab(2,1,mri)/100.d0
      tib=tb
      if(y.lt.tab(1,1,mri)) return
      do i=2,9
         ii=i
         rate=tab(2,i,mri)/100.d0
         if(y.gt.tab(1,i,mri)) then 
            tib=(tab(1,i,mri)-tab(1,i-1,mri))*rate
            tb=tb+tib
         else
            tib=(y-tab(1,i-1,mri))*tab(2,i,mri)/100d0
            topup=tib
            tb=tb+tib
            exit
         endif
      enddo 
c gfr tax all income at top rate
c gfrm1 tax on next lower bracket time threshold
c tbm1 regular tax on next lower bracket times threshold
c rba recapture base amount
c iba incremental base amount
c e6 excess of line 1 over...
c e7 lessor of line6 or 50000
c e8 divide line 7 by 50000
c e9 multiply iba by e8
c taxbc add lines 3,4,9

      if(y.gt.107650d0) then
         gfr  =y*tab(2,ii  ,mri)/100d0
         gfrm1=tab(1,ii-1,mri)*tab(2,ii-1,mri)/100d0
         tbm1=tb-topup
         rba=max(430d0,gfrm1-tbm1)
         iba=int((tab(2,ii,mri)-tab(2,ii-1,mri))
     &       *tab(1,ii-1,mri)/100d0)
         e6=max(0d0,agi-max(107650d0,tab(1,ii-1,mri)))
         e7=min(e6,50000d0)
         e8=min(1.d0,e7/50000d0)
         e9=iba*e8 
         taxbc=tb+rba+e9
      else
         taxbc=tb
      endif
      return 
      end


      subroutine nytax22x(agi,y,mri,taxbc)
      implicit double precision(a-h,o-z)
      dimension tab(2,10,3)
      real iba
      data tab/
     s      8500.d0,  4.00d0,   11700.d0, 4.5d0 ,  13900.d0, 5.25d0,
     2     80650.d0,  5.85d0,  215400.d0, 6.25d0,1077550.d0, 6.85d0,
     2         5.d6,  9.65d0,      25.d6,10.30d0,1.d20,10.90d0,2*0.d0,
     h    12800.0d0,   4.0d0,  17650.0d0, 4.50d0, 20900.0d0, 5.25d0,
     &   107650.0d0,  5.85d0, 269300.0d0, 6.25d0,1616450.d0, 6.85d0,
     &         5.d6,  9.65d0,      25.d6,10.30d0,1.d20,10.90d0,2*0d0,
     m     17150.d0,   4.0d0 ,  23600.d0, 4.5d0 ,  27900.d0,  5.25d0,          
     &    161550.d0,  5.85d0  ,323200.d0, 6.25d0,2155350.d0,  6.85d0,
     &   5000000.d0  ,9.65d0,25000000.d0,10.30d0,1.d20,10.90d0,2*0d0/

      tb=min(y,tab(1,1,mri))*tab(2,1,mri)/100.d0
      do i=2,10
         ii=i
         rate=tab(2,i,mri)/100.d0
         if(y.gt.tab(1,i,mri)) then 
            tb=tb+(tab(1,i,mri)-tab(1,i-1,mri))*rate
         else
            topup=(max(0d0,y-tab(1,i-1,mri)))*tab(2,i,mri)/100d0
            tb=tb+topup
            exit
         endif
      enddo 
      
c gfr tax all income at top rate
c gfrm1 tax on next lower bracket time threshold
c tbm1 regular tax on next lower bracket times threshold
c rba recapture base amount
c iba incremental base amount
c e6 excess of line 1 over...
c e7 lessor of line6 or 50000
c e8 divide line 7 by 50000
c e9 multiply iba by e8
c taxbc add lines 3,4,9

      if(y.gt.107650d0) then
         gfr  =tab(1,ii  ,mri)*tab(2,ii  ,mri)/100d0
         gfrm1=tab(1,ii-1,mri)*tab(2,ii-1,mri)/100d0
         tbm1=tb-topup
         rba=max(430d0,gfrm1-tbm1)
         iba=int((tab(2,ii,mri)-tab(2,ii-1,mri))
     &       *tab(1,ii-1,mri)/100d0)
         e6=max(0d0,agi-max(107650d0,tab(1,ii-1,mri)))
         e7=min(e6,50000d0)
         e8=min(1.d0,e7/50000d0)
         e9=iba*e8 
         taxbc=tb+rba+e9
      else
         taxbc=tb
      endif
      return 
      end

      double precision function ny21round(amount,scale)
c Round a half-unit tie away from zero. The error bound uses
c the inputs before cancellation, in the same units (dollars
c or cents) as the amount being rounded.
      implicit none
      double precision amount,scale,tie
      tie=aint(abs(amount))+.5d0
      if(abs(abs(amount)-tie).le.64d0*epsilon(1d0)*scale) then
         ny21round=anint(sign(tie,amount))
      else
         ny21round=anint(amount)
      endif
      end

      subroutine ny21eiclines(d,c,extnd,earned,fagi)
c IT-201-I (2021), p. 3 and IT-215-I, pp. 2-3. Round each form
c line to whole dollars before adding the lines for each lookup.
      implicit none
      double precision d(255),c(255),dd(255),extnd(0:100)
      double precision x(55),step(0:99),fdiff,line(18),scale(18)
      double precision ssmax,base,net,room,tax,seded,profit(3,2)
      double precision filing,width,excess,gross,earned,fagi
      double precision ny21round,pscale,dedscale,adjust,losslim
      double precision escale,rent,bus,bscale,other,oscale
      double precision gains(2),prop(4)
      integer i49,k,mtr
      common/xcom/x
      common/mtrstep/fdiff,mtr

c Net original components first, then add the actual trial step.
c Never recover the step by subtracting two large amounts.
      step=0d0
      step(mtr)=fdiff
      i49=int(extnd(49))
      profit(:,1)=[x(53),d(211),d(212)]
      profit(:,2)=[x(54),d(214),d(215)]

c Schedule SE lines 4a, 4c and 9-13 for each spouse, before
c option 49. The business slots already reflect option 89.
c d(85:86) include the payroll split of a combined wage step.
      base=ssmax(2021)
      seded=0d0
      do k=1,2
         net=sum(profit(:,k))
         pscale=sum(abs(profit(:,k)))
         if(k.eq.1) then
            net=net+step(17)
            pscale=pscale+abs(step(17))
         endif
         if(net.le.0d0) cycle
         net=ny21round(92.35d0*net,100d0*pscale)
         if(net.lt.40000d0) cycle
c Lines 10 and 11 start with rounded cents. Only a binding
c wage ceiling brings the wage subtraction into line 10.
         room=100d0*max(0d0,base-max(0d0,d(84+k)))
         tax=ny21round(.029d0*net,net)
         if(net.le.room) then
            tax=tax+ny21round(.124d0*net,net)
         elseif(room.gt.0d0) then
            pscale=100d0*(base+max(0d0,d(84+k)))
            tax=tax+ny21round(.124d0*room,pscale)
         endif
         seded=seded+ny21round(tax/2d0,tax)
      enddo
      seded=seded/100d0
      dedscale=abs(seded)

c nlaw restores excluded inputs. Omit them from the worksheet,
c keeping the payroll deduction. Take dividends directly from x
c before taxsim adds its mill, including for combined income.
      dd=d
      if(i49.ge.1.and.i49.le.255) dd(i49)=0d0
      line=0d0
      scale=0d0
c Option 49 can exclude total wages (11). Omitting a payroll
c slot (85 or 86) does not remove wages already in the total.
      if(i49.ne.11) then
         line(1)=x(11)+x(12)+step(11)+step(85)+step(86)
         scale(1)=sum(abs(x(11:12)))+sum(abs(step([11,85,86])))
      endif
      line(2)=dd(14)
      if(i49.ne.14) scale(2)=abs(x(14))+abs(step(14))
      if(i49.ne.12) then
         line(3)=x(13)+step(12)
         scale(3)=abs(x(13))+abs(step(12))
      endif
      line(4)=dd(22)
      scale(4)=abs(dd(22))
      line(5)=dd(21)+dd(23)
      scale(5)=abs(dd(23))
      if(i49.ne.21) scale(5)=scale(5)+abs(x(18))+abs(step(21))

      if(i49.eq.17) then
         profit(1,:)=0d0
         step(17)=0d0
      endif
      profit(2:3,1)=dd(211:212)
      profit(2:3,2)=dd(214:215)
      line(6)=sum(profit)+step(17)
      scale(6)=sum(abs(profit))+abs(step(17))

c Schedule D lines 16 and 21. Only the allowed loss reaches AGI.
      gains=x(15:16)
      if(i49.eq.68) gains(1)=0d0
      if(i49.eq.70) gains(2)=0d0
      if(i49.eq.68.or.i49.eq.70) step(i49)=0d0
      line(7)=sum(gains)+step(68)+step(70)+dd(18)
      scale(7)=sum(abs(gains))+abs(step(68))+abs(step(70))
     &        +abs(dd(18))
      losslim=filing(int(d(2)),3000.,3000.,3000.,1500.)
      if(line(7).le.-losslim) then
         line(7)=-losslim
         scale(7)=losslim
      endif
      line(8)=dd(19)
      scale(8)=abs(dd(19))
      line(10)=dd(20)+dd(72)
      scale(10)=abs(dd(72))
      if(i49.ne.20) scale(10)=scale(10)+abs(x(19))+abs(step(20))

c Schedule E. Option 89 includes both professional amounts in
c otherprop before exclusions. Keep law87's option 86 override
c and rental loss limit for a negative rent trial.
      prop=[x(17),0d0,0d0,dd(213)]
      if(extnd(89).gt.0d0) prop(2:3)=[x(3),x(23)]
      if(i49.eq.79) then
         prop(1:3)=0d0
         step(79)=0d0
      endif
      line(11)=sum(prop)+sum(dd(74:78))+step(79)
      escale=sum(abs(prop))+sum(abs(dd(74:78)))+abs(step(79))
      if(extnd(86).gt.0d0) then
         line(11)=c(8)
         escale=abs(c(8))
      else
         line(11)=line(11)+max(0d0,dd(73))
         escale=escale+max(0d0,dd(73))
      endif
c law87 adds any allowed rental loss after Form 461.
      rent=min(0d0,c(151))
      line(11)=line(11)+rent
      scale(11)=escale+abs(rent)

c Keep federal UI, excess business loss and other adjustments.
c Replace only the combined payroll deduction.
      line(14)=c(78)
      if(i49.ne.82) scale(14)=max(x(21),x(35)+x(36))+abs(step(82))
      other=dd(24)+dd(224)
      oscale=abs(dd(24))+abs(dd(224))
      line(16)=other+c(226)
      scale(16)=oscale
      bus=line(6)+line(11)
      bscale=scale(6)+scale(11)
      if(c(226).gt.0d0) then
c Form 461 lines 14-16. Gross components feed the add-back,
c but only the allowed loss and later rent reach section 86.
         losslim=262000d0*dd(7)
         scale(16)=oscale+scale(6)+escale+losslim
         bus=-losslim+rent
         bscale=losslim+abs(rent)
      endif
      adjust=c(17)-.5d0*c(175)
      line(18)=adjust+seded
      scale(18)=abs(adjust)+dedscale

c IRC 86. Use unrounded lines and law87's exclusion (option 17).
c Keep half of gross benefits through both tiers.
      gross=c(84)
      if(gross.gt.0d0) then
         excess=max(0d0,sum(line(1:5))+sum(line(7:10))+bus
     &          +line(14)+other-line(18)
     &          +.5d0*gross-c(203))
         width=filing(int(dd(2)),9000.,12000.,9000.,0.)
         line(15)=min(.85d0*gross,.5d0*min(gross,width,excess)
     &            +.85d0*max(0d0,excess-width))
c Either gross-benefit cap can make the income inputs inactive.
         if(excess.gt.0d0) then
            scale(15)=abs(x(20))+abs(step(91))
            if(line(15).lt..85d0*gross.and.
     &         (excess.gt.width.or.excess.lt.gross)) then
               scale(15)=scale(15)+sum(scale(1:5))+sum(scale(7:10))
     &            +bscale+scale(14)+oscale+scale(18)+abs(c(203))
               if(excess.gt.width) scale(15)=scale(15)+width
            endif
         endif
      endif

c IT-215 lines 6 and 8. Exclude alimony from earnings. Only
c benefits, excess losses and adjustments go through cents.
      earned=ny21round(line(6)-seded,scale(6)+dedscale)
      do k=1,18
         if(k.eq.15.or.k.eq.16.or.k.eq.18) then
            line(k)=ny21round(100d0*line(k),100d0*scale(k))/100d0
            scale(k)=abs(line(k))
         endif
         line(k)=ny21round(line(k),scale(k))
      enddo
      earned=line(1)+earned
      fagi=sum(line(1:16))-line(18)
      end

      subroutine nytax77(d,c,statax,law)                                  
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2024,las=1)
      common/xcom/x(55)
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
       common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/rates/mrate                                                        
      double precision mrate,famded, lowfam(2,9)                                
      dimension d(255),c(255),aif92(1991:2012)                          
      dimension hifam1(2,7), hifam2(2,9), famtab(2,4)                           
c tax rates for NY State Tax                                                    
      dimension tab(2,15), tab86(2,13),chld96(2,12),earate(1994:last)           
      dimension tb(2,15)                                                        
      dimension tab87m(2,8), tab87s(2,8),tab87h(2,8)                            
      dimension tab88m(2,7), tab88s(2,7), tab88h(2,7), ptab85(2,8)              
      dimension tab89m(2,5), tab89s(2,5), tab89h(2,5)                           
      dimension tab95m(2,4), tab95s(2,7), tab95h(2,4)                           
      dimension tab96m(2,5), tab96s(2,5), tab96h(2,5)                           
      dimension tab97m(2,5), tab97s(2,5), tab97h(2,5)                           
      dimension tab03m(2,6), tab03s(2,6), tab03h(2,6)                           
      dimension tab04m(2,7), tab04s(2,7), tab04h(2,7)                           
      dimension tb04m(2,7), tb04s(2,7), tb04h(2,7)                              
      dimension tab06m(2,5), tab06s(2,5), tab06h(2,5)                           
      dimension tab09m(2,7), tab09s(2,7), tab09h(2,7)                           
      dimension tab12m(2,8), tab12s(2,8), tab12h(2,8)                           
      dimension tab18m(2,8), tab18s(2,8), tab18h(2,8),tab18(2,8)                
      dimension tab21m(2,10), tab21s(2,10), tab21h(2,10),tab21(2,10)            
      dimension tab22(2,9,3),tab23(2,9,3)                                                                          
      dimension pmxt78(2,4), emax78(2,4), ptab78(2,4), etab78(2,4)              
      dimension emax81(2,3), ptab81(2,4), etab81(2,5), ptab82(2,5)              
      dimension ed(2001:last), perc(2001:last), aif12(2012:last)                
      dimension rebate23(2,4)
      double precision max78(2,3),max80(2,4),max81(2,5),max85(2,6),             
     & max86(2,6),old(2,19),young(2,19)                                         
      dimension stdr(1977:1984),stdmax(1977:1984)                               
      dimension stdm(1977:last),stds(1977:last),stdh(1977:last),                
     & stdd(1987:last)                                                          
      dimension xded(7),xmp(1977:last),rbt22(2,4),                                         
     & phitem(2018:last),phites(2018:last),phiteh(2018:last)                    
      dimension htab1(2,5),htabs(2,7),htabm(2,9),htabd(2,4)                     
      integer sep                                                               
      dimension add12(7,2012:2022),rtmax(0:3,2012:last),ss(2018:2025)           
      data rebate23/10000d0,1d0,25000d0,.75d0,50000d0,.5d0,1d20,0d0/
        data rbt22/10000.d0,1.d0,25000.d0,.75d0,
     & 50000.d0,.5d0,1.d20,.25d0/

      dimension chcrm(0:6)
      data chcrm/0,3000,6000,7500,8500,9000,9500/
      
c Itemized deduction limitation 
c beginning of new supplementary tax parameters for 2021+
c     bracket rates
      dimension strate1(2021:2021),strate2(2021:2021),
     & strate3(2021:2021),strate4(2021:2021),
     & strate5(2021:2021),strate6(2021:2021)
      logical in,hhsep86,childless21
      double precision nyearn,nyagi,ny21round

c Empire State Child Credit (worksheet A)
      dimension ctca24(7)
      data ctca24/75000d0,110000d0,55000d0,4*75000d0/

      dimension hhca(2,9,2)
c New York State Household Credit 
      data hhca/
     s  5000d0,75d0,   6000d0,60d0,   7000d0,50d0,
     s 20000d0,45d0,  25000d0,40d0,  28000d0,20d0,
     s    1d20, 0d0,     1d20, 0d0,     1d20, 0d0,
     j  5000d0,90d0,   6000d0,75d0,   7000d0,65d0,
     j 20000d0,60d0,  22000d0,60d0,  25000d0,50d0,
     j 28000d0,40d0,  32000d0,20d0,     1d20, 0d0/
      data strate1/ 5.97d-2/
      data strate2/ 6.33d-2/
      data strate3/ 6.85d-2/
      data strate4/ 9.65d-2/
      data strate5/10.30d-2/
      data strate6/10.90d-2/
c     agi thresholds for married:
      dimension stma1(2021:2021),stma2(2021:2021),stma3(2021:2021),
     & stma4(2021:2021),stma5(2021:2021),stma6(2021:2021)
      data stma1/  107.65d3/
      data stma2/  161.55d3/
      data stma3/  323.20d3/
      data stma4/ 2155.35d3/
      data stma5/ 5000.00d3/
      data stma6/25000.00d3/
c     taxinc thresholds for married:
      dimension stmi1(2021:2021),stmi2(2021:2021),stmi3(2021:2021),
     & stmi4(2021:2021)
      data stmi1/  161.55d3/
      data stmi2/  323.20d3/
      data stmi3/ 2155.35d3/
      data stmi4/ 5000.00d3/
c     wsline6 amounts for married:
      dimension stmx1(2021:2021),stmx2(2021:2021),stmx3(2021:2021),
     & stmx4(2021:2021),stmx5(2021:2021),stmx6(2021:2021)
      data stmx1/    0.d0/
      data stmx2/  474.d0/
      data stmx3/ 1056.d0/
      data stmx4/ 2736.d0/
      data stmx5/63086.d0/
      data stmx6/95586.d0/
c     agi thresholds for single:
      dimension stsa1(2021:2021),stsa2(2021:2021),stsa3(2021:2021),
     & stsa4(2021:2021),stsa5(2021:2021)
      data stsa1/  107.65d3/
      data stsa2/  215.40d3/
      data stsa3/ 1077.55d3/
      data stsa4/ 5000.00d3/
      data stsa5/25000.00d3/
c     taxinc thresholds for single:
      dimension stsi1(2021:2021),stsi2(2021:2021),stsi3(2021:2021)
      data stsi1/  215.40d3/
      data stsi2/ 1077.55d3/
      data stsi3/ 5000.00d3/
c     wsline6 amounts for single:
      dimension stsx1(2021:2021),stsx2(2021:2021),stsx3(2021:2021),
     & stsx4(2021:2021),stsx5(2021:2021)
      data stsx1/    0.d0/
      data stsx2/  526.d0/
      data stsx3/ 1646.d0/
      data stsx4/31817.d0/
      data stsx5/64317.d0/
c     agi thresholds for HoH:
      dimension stha1(2021:2021),stha2(2021:2021),stha3(2021:2021),
     & stha4(2021:2021),stha5(2021:2021)
      data stha1/  107.65d3/
      data stha2/  269.30d3/
      data stha3/ 1616.45d3/
      data stha4/ 5000.00d3/
      data stha5/25000.00d3/
c     taxinc thresholds for HoH:
      dimension sthi1(2021:2021),sthi2(2021:2021),sthi3(2021:2021)
      data sthi1/  269.30d3/
      data sthi2/ 1616.45d3/
      data sthi3/ 5000.00d3/
c     wsline6 amounts for HoH:
      dimension sthx1(2021:2021),sthx2(2021:2021),sthx3(2021:2021),
     & sthx4(2021:2021),sthx5(2021:2021)
      data sthx1/    0.d0/
      data sthx2/  742.d0/
      data sthx3/ 2143.d0/
      data sthx4/47403.d0/
      data sthx5/79903.d0/
c end of new supplementary tax parameters for 2021+
c Itemized deduction limitation 2018+
      data phitem /320000.d0,327750.d0,
     2 334000.d0,338850.d0,349000.d0,375850d0,396250d0/                     
      data phites /266700.d0,273150.d0,
     2 278300.d0,282400.d0,290850.d0,313200d0,330200d0/                     
      data phiteh /293350.d0,300450.d0,
     2 306150.d0,310600.d0,319950.d0,344500d0,363250d0/                     
      data ss/    128400.d0, 135900.d0,142500.d0,148800.d0,155100.d0,           
     & 161700.d0, 168300.d0, 175200.d0/                                         
      data rtmax/                                                               
     2  .0645d0,.0665d0,.0685d0,.0882d0,                                        
     3  .0645d0,.0665d0,.0685d0,.0882d0,                                        
     4  .0645d0,.0665d0,.0685d0,.0882d0,                                        
     5  .0645d0,.0665d0,.0685d0,.0882d0,                                        
     6  .0645d0,.0665d0,.0685d0,.0882d0,                                        
     7  .0645d0,.0665d0,.0685d0,.0882d0,                                        
     8  .0633d0,.0657d0,.0685d0,.0882d0,                                        
     9  .0621d0,.0649d0,.0685d0,.0882d0,                                        
     &  .0609d0,.0641d0,.0685d0,.0882d0,                                        
     1  .0597d0,.0633d0,.0685d0,.0695d0,                                        
     2  .0625d0,.0625d0,.0685d0,.0695d0,                                        
     3  .0600d0,.0600d0,.0685d0,.0695d0,                                        
     4  .0600d0,.0600d0,.0685d0,.0695d0/                                        
c rtmax and add12 from IT-201(Tax Computation Worksheets)                       
      data add12/                                                               
     2  634.0d0, 934.0d0, 1534.0d0, 467.0d0, 867.0d0,675.0d0,1175.0d0,          
     3  652.0d0, 961.0d0, 1578.0d0, 480.0d0, 892.0d0,695.0d0,1209.0d0,          
     4  662.0d0, 976.0d0, 1604.0d0, 487.0d0, 905.0d0,706.0d0,1229.0d0,          
     5  672.0d0, 991.0d0, 1628.0d0, 494.0d0, 919.0d0,716.0d0,1247.0d0,          
     6  677.0d0, 998.0d0, 1640.0d0, 497.0d0, 925.0d0,720.0d0,1255.0d0,          
     7  681.0d0,1004.0d0, 1650.0d0, 500.0d0, 930.0d0,725.0d0,1263.0d0,          
     8  629.0d0,1017.0d0, 1922.0d0, 506.0d0,1109.0d0,729.0d0,1483.0d0,          
     9  577.0d0,1030.0d0, 2193.0d0, 513.0d0,1288.0d0,733.0d0,1703.0d0,          
     &  526.0d0,1043.0d0, 2465.0d0, 519.0d0,1467.0d0,738.0d0,1923.0d0,          
     1  526.0d0,1056.0d0, 2736.0d0, 526.0d0,1646.0d0,742.0d0,2143.0d0,
     2  536.0d0,1076.0d0, 3016.0d0, 536.0d0,1829.0d0,752.0d0,2368.0d0/          
                                                                                
      data aif12 /1.0d0,1.025d0,1.0375d0, 1.05d0,1.05625d0,1.075d0,             
     8 6*1.0765d0,las*1.0765d0 /                                                             
      data perc/ .25d0,  .5d0,   .75d0, 20*1.0d0,las*1.d0/                               
      data ed/ 50.0d0,100.0d0,150.0d0 , 20*200.0d0,las*200.d0/                             
c earate from IT-215                                                            
      data earate/
     & .075d0,.1d0,4*.2d0,.225d0,.25d0,.275d0,21*.3d0,las*.3d0/               
      data aif92/                                                               
     &      1.0d0,     1.0525d0, 1.0845d0, 1.118d0 , 1.147d0 , 1.1795d0,        
     &    1.212d0,     1.2450d0, 1.2660d0, 1.2895d0, 1.3295d0, 1.3730d0,        
     &    1.395d0,     1.4270d0, 1.4595d0, 1.5050d0, 1.5640d0, 1.5995d0,        
     &    1.668d0,   2*1.6955d0, 1.7365d0/                                      
      data lowfam/                                                              
     &     31000.0d0,    .0d0, 32000.0d0, 500.0d0, 33000.0d0, 1000.0d0,         
     &     34000.0d0,1500.0d0, 35000.0d0,2000.0d0, 36000.0d0, 2500.0d0,         
     &     37000.0d0,    .0d0, 38000.0d0,    .0d0,     1.e20,   1.e20/          
      data hifam1/                                                              
     &     31000.0d0,3000.0d0, 32000.0d0,2500.0d0, 33000.0d0, 2000.0d0,         
     &     34000.0d0,1500.0d0, 35000.0d0,1000.0d0, 36000.0d0,  500.0d0,         
     &         1.e20,    .0d0/                                                  
      data hifam2/                                                              
     &      31000.0d0,4000.0d0, 32000.0d0,3500.0d0, 33000.0d0, 3000.0d0,        
     &      34000.0d0,2500.0d0, 35000.0d0,2000.0d0, 36000.0d0, 1500.0d0,        
     &      37000.0d0,1000.0d0, 38000.0d0, 500.0d0,     1.e20,     .0d0/        
      data chld96/                                                              
     &      10000.0d0, .3d0  , 10400.0d0, .295d0, 10800.0d0, .285d0,            
     &      11200.0d0, .275d0, 11600.0d0, .265d0, 12000.0d0, .255d0,            
     &      12400.0d0, .245d0, 12800.0d0, .235d0, 13200.0d0, .225d0,            
     &      13600.0d0, .215d0, 13999.0d0, .205d0,     1.e20, .2d0/              
      data tb/                                                                  
     &       1000.0d0,  2.0d0,  3000.0d0,  3.0d0,  5000.0d0,  4.0d0,            
     &       7000.0d0,  5.0d0,  9000.0d0,  6.0d0, 11000.0d0,  7.0d0,            
     &      13000.0d0,  8.0d0, 15000.0d0,  9.0d0, 17000.0d0, 10.0d0,            
     &      19000.0d0, 11.0d0, 21000.0d0, 12.0d0, 23000.0d0, 13.0d0,            
     &      25000.0d0,   .0d0, 30000.0d0,   .0d0,     1.e20,   .0d0/            
      data tab86/                                                               
     &       1000.0d0,  2.0d0,  3000.0d0,  3.0d0,  5000.0d0,  4.0d0,            
     &       7000.0d0,  5.0d0,  9000.0d0,  6.0d0, 11000.0d0,  7.0d0,            
     &      13500.0d0,  8.0d0, 16000.0d0,  9.0d0, 18500.0d0, 10.0d0,            
     &      21000.0d0, 11.0d0, 23500.0d0, 12.0d0, 26000.0d0, 13.0d0,            
     &          1.e20, 13.5d0/                                                  
c 1987                                                                          
      data tab87m/                                                              
     &       1700.0d0,  2.0d0,  5000.0d0,  3.0d0,  8300.0d0,  4.0d0,            
     &      11700.0d0,  5.0d0, 15000.0d0,  6.0d0, 18300.0d0,  7.0d0,            
     &      23300.0d0,  8.0d0,     1.e20,  8.5d0/                               
      data tab87s/                                                              
     &       1000.0d0,  2.0d0,  3000.0d0,  3.0d0,  5000.0d0,  4.0d0,            
     &       7000.0d0,  5.0d0,  9000.0d0,  6.0d0, 11000.0d0,  7.0d0,            
     &      14000.0d0,  8.0d0,     1.e20,  8.5d0/                               
      data tab87h/                                                              
     &       1300.0d0,  2.0d0,  3400.0d0,  3.0d0,  5600.0d0,  4.0d0,            
     &       7800.0d0,  5.0d0, 10100.0d0,  6.0d0, 12400.0d0,  7.0d0,            
     &      15400.0d0,  8.0d0,     1.e20,  8.5d0/                               
c 1988                                                                          
      data tab88m/                                                              
     &      6000.0d0,   3.0d0, 10200.0d0,  4.0d0, 14600.0d0,  5.0d0,            
     &     18800.0d0,   6.0d0, 24800.0d0,  7.0d0, 34000.0d0,  8.0d0,            
     &         1.e20,   8.375d0/                                                
      data tab88s/                                                              
     &      3000.0d0,   3.0d0,  5100.0d0,  4.0d0,  7300.0d0,  5.0d0,            
     &      9400.0d0,   6.0d0, 12400.0d0,  7.0d0, 17000.0d0,  8.0d0,            
     &         1.e20,   8.375d0/                                                
      data tab88h/                                                              
     &      3800.0d0,   3.0d0,  6000.0d0,  4.0d0,  8300.0d0,  5.0d0,            
     &     10500.0d0,   6.0d0, 13600.0d0,  7.0d0, 18300.0d0,  8.0d0,            
     &         1.e20,   8.375d0/                                                
c 1989                                                                          
      data tab89m/                                                              
     &     11000.0d0,   4.0d0, 16000.0d0,  5.0d0, 22000.0d0,  6.0d0,            
     &     26000.0d0,   7.0d0,     1.e20,  7.875d0/                             
      data tab89s/                                                              
     &      5500.0d0,   4.0d0,  8000.0d0,  5.0d0, 11000.0d0,  6.0d0,            
     &     13000.0d0,   7.0d0,     1.e20,  7.875d0/                             
      data tab89h/                                                              
     &      7500.0d0,   4.0d0, 11000.0d0,  5.0d0, 15000.0d0,  6.0d0,            
     &     17000.0d0,   7.0d0,     1.e20,  7.875d0/                             
c 1995                                                                          
      data tab95m/                                                              
     &     13000.0d0,   4.6d0, 19000.0d0,  5.6d0, 25000.0d0,  6.6d0,            
     &         1.e20,   7.59375d0/                                              
      data tab95s/                                                              
     &      6000.0d0,   4.6d0,   7000.0d0, 5.1d0,  9000.0d0,  5.5d0,            
     &     10000.0d0,   6.0d0,  12000.0d0, 6.5d0, 13000.0d0,  7.2d0,            
     &         1.e20,   7.59375d0/                                              
      data tab95h/                                                              
     &     10000.0d0,   4.6d0,  14000.0d0, 5.6d0, 19000.0d0,  6.6d0,            
     &         1.e20,   7.59375d0/                                              
c 1996                                                                          
      data tab96m/                                                              
     &     11000.0d0,   4.0d0,  16000.0d0, 5.0d0, 22000.0d0,  6.0d0,            
     &     26000.0d0,   7.0d0,      1.e20, 7.125d0/                             
      data tab96s/                                                              
     &      5500.0d0,   4.0d0,   8000.0d0, 5.0d0, 11000.0d0,  6.0d0,            
     &     13000.0d0,   7.0d0,      1.e20, 7.125d0/                             
      data tab96h/                                                              
     &      7500.0d0,   4.0d0,  11000.0d0, 5.0d0, 15000.0d0,  6.0d0,            
     &     17000.0d0,   7.0d0,      1.e20, 7.125d0/                             
c 1997                                                                          
      data tab97s/                                                              
     &      8000.0d0,   4.0d0,  11000.0d0, 4.5d0, 13000.0d0,  5.25d0,           
     &     20000.0d0,   5.9d0,      1.e20, 6.85d0/                              
      data tab97m/                                                              
     &     16000.0d0,   4.0d0,  22000.0d0, 4.5d0, 26000.0d0,  5.25d0,           
     &     40000.0d0,   5.9d0,      1.e20, 6.85d0/                              
      data tab97h/                                                              
     &     11000.0d0,   4.0d0,  15000.0d0, 4.5d0, 17000.0d0,  5.25d0,           
     &     30000.0d0,   5.9d0,      1.e20,  6.85d0/                             
c 2003                                                                          
      data tab03s/                                                              
     &      8000.0d0,   4.0d0,  11000.0d0, 4.5d0 , 13000.0d0,  5.25d0,          
     &     20000.0d0,   5.9d0, 100000.0d0, 6.85d0,     1.e20,  7.50d0/          
      data tab03m/                                                              
     &     16000.0d0,   4.0d0,  22000.0d0, 4.5d0 , 26000.0d0,  5.25d0,          
     &     40000.0d0,   5.9d0, 150000.0d0, 6.85d0,     1.e20,  7.50d0/          
      data tab03h/                                                              
     &     11000.0d0,   4.0d0,  15000.0d0, 4.5d0 , 17000.0d0,  5.25d0,          
     &     30000.0d0,   5.9d0, 125000.0d0, 6.85d0,     1.e20,  7.50d0/          
c 2004-2005                                                                     
      data tb04s/                                                               
     &      8000.0d0,   4.0d0,  11000.0d0, 4.5d0 , 13000.0d0,  5.25d0 ,         
     &     20000.0d0,   5.9d0, 100000.0d0, 6.85d0,500000.0d0,  7.375d0,         
     &         1.e20,   7.7d0 /                                                 
      data tb04m/                                                               
     &     16000.0d0,   4.0d0,  22000.0d0, 4.5d0 , 26000.0d0,  5.25d0 ,         
     &     40000.0d0,   5.9d0, 150000.0d0, 6.85d0,500000.0d0,  7.375d0,         
     &         1.e20,   7.7d0 /                                                 
      data tb04h/                                                               
     &     11000.0d0,   4.0d0,  15000.0d0, 4.5d0 , 17000.0d0,  5.25d0 ,         
     &     30000.0d0,   5.9d0, 125000.0d0, 6.85d0,500000.0d0,  7.375d0,         
     &         1.e20,   7.7d0 /                                                 
c 2006                                                                          
      data tab06s/                                                              
     &      8000.0d0,   4.0d0,  11000.0d0, 4.5d0 , 13000.0d0,  5.25d0 ,         
     &     20000.0d0,   5.9d0,      1.e20, 6.85d0/                              
      data tab06m/                                                              
     &     16000.0d0,   4.0d0,  22000.0d0, 4.5d0 , 26000.0d0,  5.25d0 ,         
     &     40000.0d0,   5.9d0,      1.e20, 6.85d0/                              
      data tab06h/                                                              
     &     11000.0d0,   4.0d0,  15000.0d0, 4.5d0 , 17000.0d0,  5.25d0,          
     &     30000.0d0,   5.9d0,      1.e20, 6.85d0/                              
c 2009                                                                          
      data tab09m/                                                              
     &     16000.0d0,   4.0d0,  22000.0d0, 4.5d0 , 26000.0d0,  5.25d0,          
     &     40000.0d0,   5.9d0, 300000.0d0, 6.85d0,500000.0d0, 7.860d0,          
     &         1.e20,   8.97d0/                                                 
      data tab09s/                                                              
     &      8000.0d0,   4.0d0,  11000.0d0, 4.5d0 , 13000.0d0,  5.25d0,          
     &     20000.0d0,   5.9d0, 200000.0d0, 6.85d0,500000.0d0,  7.86d0,          
     &         1.e20,   8.97d0/                                                 
      data tab09h/                                                              
     &     11000.0d0,   4.0d0,  15000.0d0, 4.5d0 , 17000.0d0,  5.25d0,          
     &     30000.0d0,   5.9d0, 250000.0d0, 6.85d0,500000.0d0,  7.86d0,          
     &         1.e20,   8.97d0/                                                 
c 2012                                                                          
      data tab12m/                                                              
     &     16000.d0,   4.0d0 ,  22000.d0, 4.5d0 , 26000.d0,  5.25d0,            
     &     40000.d0,   5.9d0 , 150000.d0, 6.45d0,300000.d0,  6.65d0,            
     &   2000000.d0,   6.85d0,     1.e20,   8.82d0/                             
      data tab12s/                                                              
     &      8000.d0,   4.0d0 ,  11000.d0, 4.5d0 , 13000.d0,  5.25d0,            
     &     20000.d0,   5.9d0 ,  75000.d0, 6.45d0,200000.d0,  6.65d0,            
     &   1000000.d0,   6.85d0,     1.e20, 8.82d0/                               
      data tab12h/                                                              
     &     12000.0d0,   4.0d0 ,  16500.0d0, 4.5d0 , 19500.0d0,  5.25d0,         
     &     30000.0d0,   5.9d0 , 100000.0d0, 6.45d0,250000.0d0,  6.65d0,         
     &   1500000.0d0,   6.85d0,      1.e20,   8.82d0/                           
c 2018-2020                                                                     
      data tab18m/                                                              
     &     17150.d0,   4.0d0 ,  23600.d0, 4.5d0 , 27900.d0,  5.25d0,            
     &     43000.d0,   5.9d0 , 161500.d0, 6.33d0,323200.d0,  6.57d0,            
     &   2155350.d0,   6.85d0,     1.e20, 8.82d0/                               
      data tab18s/                                                              
     &      8500.d0,   4.0d0 ,  11700.d0, 4.5d0 , 13900.d0,  5.25d0,            
     &     21400.d0,   5.9d0 ,  80650.d0, 6.33d0,215400.d0,  6.57d0,            
     &   1077550.d0,   6.85d0,     1.e20, 8.82d0/                               
      data tab18h/                                                              
     &     12800.0d0,   4.0d0 ,  17650.0d0, 4.5d0 , 20900.0d0,  5.25d0,         
     &     32200.0d0,   5.9d0 , 107650.0d0, 6.33d0,269300.0d0,  6.57d0,         
     &   1616450.0d0,   6.85d0,      1.e20,   8.82d0/                           
c 2021                                                                         
      data tab21m/                                                              
     &     17150.d0,   4.0d0 ,  23600.d0, 4.5d0 , 27900.d0,  5.25d0,            
     &     43000.d0,   5.9d0 , 161550.d0, 5.97d0,323200.d0,  6.33d0,            
     &   2155350.d0,   6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0/         
      data tab21s/                                                              
     &      8500.d0,   4.0d0 ,  11700.d0, 4.5d0 , 13900.d0,  5.25d0,            
     &     21400.d0,   5.9d0 ,  80650.d0, 5.97d0,215400.d0,  6.33d0,            
     &   1077550.d0,   6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0/         
      data tab21h/                                                              
     &     12800.0d0,   4.0d0,  17650.0d0, 4.5d0 , 20900.0d0,  5.25d0,          
     &     32200.0d0,   5.9d0, 107650.0d0, 5.97d0,269300.0d0,  6.33d0,          
     &   1616450.0d0,  6.85d0, 5.e6,9.65d0, 25.e6,10.3d0, 1.e20,10.9d0/         

c 2022  
      data tab22/                                                              
     s      8500.d0,  4.00d0,   11700.d0, 4.5d0 ,  13900.d0, 5.25d0,            
     &     80650.d0,  5.85d0,  215400.d0, 6.25d0,1077550.d0, 6.85d0, 
     &   5000000.d0,  9.65d0,25000000.d0,10.30d0,     1.d20,10.90d0,
     h    12800.0d0,   4.0d0,  17650.0d0, 4.50d0, 20900.0d0, 5.25d0,          
     &   107650.0d0,  5.85d0, 269300.0d0, 6.25d0,1616450.d0, 6.85d0, 
     &         5.e6,  9.65d0,      25.e6,10.30d0,     1.e20,10.90d0,         
     m     17150.d0,   4.0d0 ,  23600.d0, 4.5d0 ,  27900.d0,  5.25d0,            
     &    161550.d0,  5.85d0  ,323200.d0, 6.25d0,2155350.d0,  6.85d0, 
     &   5000000.d0  ,9.65d0,25000000.d0, 10.30d0,  1.d20,   10.90d0/

      data tab23/                                                              
     s      8500.d0,  4.00d0,   11700.d0, 4.5d0 ,  13900.d0, 5.25d0,            
     &     80650.d0,  5.50d0,  215400.d0, 6.00d0,1077550.d0, 6.85d0, 
     &   5000000.d0,  9.65d0,25000000.d0,10.30d0,     1.d20,10.90d0,
     h    12800.0d0,   4.0d0,  17650.0d0, 4.50d0, 20900.0d0, 5.25d0,          
     &   107650.0d0,  5.50d0, 269300.0d0, 6.00d0,1616450.d0, 6.85d0, 
     &         5.e6,  9.65d0,      25.e6,10.30d0,     1.e20,10.90d0,         
     m     17150.d0,   4.0d0 ,  23600.d0, 4.5d0 ,  27900.d0,  5.25d0,            
     &    161550.d0,  5.50d0  ,323200.d0, 6.99d0,2155350.d0,  6.85d0, 
     &   5000000.d0  ,9.65d0,25000000.d0, 10.30d0,  1.d20,   10.90d0/
                                                                                
      data famtab/                                                              
     &      1000.0d0,   2.0d0 ,   3000.0d0, 3.0d0,   4000.0d0,  4.0d0,          
     &         1.e20,9999.0d0/                                                  
      data htab1/                                                               
     &      5000.0d0,  65.0d0 ,   6000.0d0,50.0d0,   7000.0d0, 40.0d0,          
     &     25000.0d0,  35.0d0 ,      1.e20,  .0d0/                              
      data htabs/                                                               
     &      5000.0d0,  75.0d0 ,   6000.0d0,60.0d0,   7000.0d0, 50.0d0,          
     &     20000.0d0,  45.0d0 ,  25000.0d0,40.0d0,  28000.0d0, 20.0d0,          
     &         1.e20,    .0d0/                                                  
      data htabm/                                                               
     &      5000.0d0,  90.0d0 ,   6000.0d0,75.0d0,   7000.0d0, 65.0d0,          
     &     20000.0d0,  60.0d0 ,  22000.0d0,60.0d0,  25000.0d0, 50.0d0,          
     &     28000.0d0,  40.0d0 ,  32000.0d0,20.0d0,      1.e20,   .0d0/          
      data htabd/                                                               
     &     20000.0d0,  15.0d0 ,  25000.0d0,10.0d0,  32000.0d0,  5.0d0,          
     &         1.e20,    .0d0/                                                  
c  not                                                                          
      data max78/                                                               
     &     21000.0d0,    .0d0 ,  23000.0d0, 1.0d0,      1.e20,  2.0d0/          
      data max80/                                                               
     &     19000.0d0,    .0d0 ,  21000.0d0, 1.0d0,  23000.0d0,  2.0d0,          
     &         1.e20,   3.0d0/                                                  
      data max81/                                                               
     &     17000.0d0,    .0d0 ,  19000.0d0, 1.0d0,  21000.0d0,  2.0d0,          
     &     23000.0d0,   3.0d0 ,      1.e20, 4.0d0/                              
      data max85/                                                               
     &     15000.0d0,    .0d0 ,  17000.0d0,   .5d0, 19000.0d0,  1.5d0,          
     &     21000.0d0,   2.5d0 ,  23000.0d0,  3.5d0,     1.e20,  4.25d0/         
      data max86/                                                               
     &     16000.0d0,    .0d0 ,  18500.0d0,   .5d0, 21000.0d0,  1.5d0,          
     &     23500.0d0,   2.5d0 ,  26000.0d0,  3.5d0,     1.e20,  4.0d0/          
      data xmp/                                                                 
     &     2*650.0d0,  700.0d0,  2* 750.0d0,  3*800.0d0,                        
     &     2*850.0d0,  900.0d0, 36*1000.0d0,las*1000.d0/                                    
      data stdr/.150d0,3*.160d0,3*.170d0,las*.170d0/                                       
c std from IT-201 line 19                                                       
      data stdm/                                                                
     &     1500.0d0, 3*1900.0d0, 4*2000.0d0,   2750.0d0,   3000.0d0,            
     &     5300.0d0,   8500.0d0, 6*9500.0d0,  10800.0d0,  12350.0d0,            
     &  4*13000.0d0,  13400.0d0,  14200.0d0,3*14600.0d0,7*15000.0d0,            
     &    15400.0d0,  15650.0d0,  15850.0d0,  15950.0d0,7*16050.0d0,
     &las*16050.d0/            
      data stds/                                                                
     &     1000.0d0, 3*1400.0d0, 4*1500.0d0, 2500.0d0, 2600.0d0,                
     &     3600.0d0,   5000.0d0, 6*6000.0d0, 6600.0d0, 7400.0d0,                
     &  16*7500.0d0,   7700.0d0,   7800.0d0, 7900.0d0, 7950.0d0,                
     &   7*8000.0d0,las*8000.d0/                                                            
      data stdh/                                                                
     &     10*0.0d0,    4600.0d0,   6000.0d0, 6*7000.0d0, 8150.0d0,             
     &    10000.0d0,16*10500.0d0,  10800.0d0,  10950.0d0,11100.0d0,             
     &    11150.0d0, 7*11200.0d0,las*11200.d0/                                               
      data stdd/
c          87-95       1996     1997-2012    2013     2014-2022                                          
     7     9*2800.0d0, 2900.0d0,16*3000.0d0, 3050.0d0,10*3100.0d0,
     2     las*3100.d0/              
      data stdmax/                                                              
     &     2000.0d0,  3*2400.0d0, 4*2500.0d0/                                   
      data pmxt78/  5400.0d0,  20.0d0,  7200.0d0, 15.0d0, 12000.0d0,            
     & 10.0d0,  1.e20, 0.0d0/                                                   
      data emax78/7200.0d0, 200.0d0, 10000.0d0, 40.0d0, 12000.0d0,              
     & 15.0d0,  1.e20, 0.0d0/                                                   
      data ptab78/  5400.0d0,  .050d0, 10000.0d0, .060d0, 12000.0d0,            
     & .070d0,  1.e20,0.0d0/                                                    
      data etab78/3600.0d0,  .040d0,  5400.0d0, .050d0,  7200.0d0,              
     & .060d0,  1.e20,0.0d0/                                                    
      data emax81/7200.0d0, 250.0d0, 13500.0d0,100.0d0,1.e20,0.0d0/             
      data ptab81/  5400.0d0,  .050d0, 10000.0d0, .060d0, 13500.0d0,            
     & .070d0,  1.e20,0.0d0/                                                    
      data etab81/3600.0d0,  .040d0,  5400.0d0, .050d0,  7200.0d0,              
     & .060d0,  13500.0d0,  .070d0, 1.e20,0.0d0/                                
      data ptab82/  3600.0d0,  .040d0,  5400.0d0,.0450d0, 10000.0d0,            
     & .0550d0, 16000.0d0, .0650d0,  1.e20, 0.0d0/                              
      data ptab85/                                                              
     & 3000.d0,.035d0, 5000.d0,.04d0, 7000.d0,.045d0, 9000.d0,.05d0,            
     &11000.d0,.055d0,14000.d0,.06d0,18000.d0,.065d0,   1.e20,0.d0/             
      data xded/ 100000.0d0, 200000.0d0, 100000.0d0,150000.0d0,                 
     & 200000.0d0, 100000.0d0,150000.0d0/                                       
      data old/ 1001.0d0,375.0d0, 2001.0d0,358.0d0, 3001.0d0,341.0d0,           
     & 4001.0d0,324.0d0,                                                        
     &          5001.0d0,307.0d0, 6001.0d0,290.0d0, 7001.0d0,273.0d0,           
     & 8001.0d0,256.0d0,                                                        
     &          9001.0d0,239.0d0,10001.0d0,222.0d0,11001.0d0,205.0d0,           
     & 12001.0d0,188.0d0,                                                       
     &         13001.0d0,171.0d0,14001.0d0,154.0d0,15001.0d0,137.0d0,           
     & 16001.0d0,120.0d0,                                                       
     &         17001.0d0,103.0d0,18001.0d0, 86.0d0,1d20,0d0/                             
      data young/                                                               
     & 1001.0d0, 75.0d0, 2001.0d0, 73.0d0, 3001.0d0, 71.0d0,                    
     & 4001.0d0, 69.0d0, 5001.0d0, 67.0d0, 6001.0d0, 65.0d0,                    
     & 7001.0d0, 63.0d0, 8001.0d0, 61.0d0, 9001.0d0, 59.0d0,                    
     &10001.0d0, 57.0d0,11001.0d0, 55.0d0,12001.0d0, 53.0d0,                    
     &13001.0d0, 51.0d0,14001.0d0, 49.0d0,15001.0d0, 47.0d0,                    
     &16001.0d0, 45.0d0,17001.0d0, 43.0d0,18001.0d0, 41.0d0,
     &     1d20,  0.0d0/                    
c The federal disability income exclusion figure in to the NY pnsion            
c exclusion, but it's not worth calculating since we have no                    
c SOI variable post-84, when        
      rt = 0.                                                                   
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      agi = c(2)                                                           
      if(law.eq.2020) agi = agi + d(82) - c(78)                         
      if(c(26).le.0.d0.and.d(58).gt.0.d0) then                          
        if(law.eq.2020) agi = agi + min(300.d0/sep,d(58))                    
        if(law.eq.2021) agi = agi + min(300.d0*d(7),d(58))                
      endif                         
c recomputed federal AGI for NYS EIC                                            
      agieic = agi                                                              

c New York State AGI ----------------  
      pension=d(20)+d(72)
      call penalloc(d,pension,59,pent,pens)
      if(d(205).lt.59.5) then 
         pent=0
      endif
      if(d(206).lt.59.5) then 
         pens=0
      endif
      agi=agi-d(22)-min(pent,20000d0)-min(pens,20000d0)
      if(law.eq.1977)  agi=agi+(.2*max(0.0d0,c(5)))                        
      if(law.ge.1978.and.law.le.1982)agi=agi+(.1*max(0.0d0,c(5)))          
      if(law.ge.1984)agi=agi-c(79) 

c Standard Deduction ----------------                                           
      if(law.le.1984) then                                                      
          if(mst.eq.1.or.mst.eq.4) then 
             stded=twn(stdr(law)*agi,stds(law),stdmax(law))              
          elseif(mst.eq.2.or.mst.eq.3.or.mst.eq.6) then 
             stded=twn(stdr(law)*agi,stdm(law),stdmax(law))                        
             stded=stded/sep                                                       
          endif                                                                   
      else if(law.ge.1985) then                                                 
        if(mst.eq.1.or.sep.eq.2) then                                           
           stded=stds(law)                                                      
        else if(mst.eq.4.or.mst.eq.7) then                                      
           stded=stdh(law)                                                      
c no head of household amount before 1987: use the single amount
           if(stded.eq.0d0) stded=stds(law)
        else                                                                    
           stded=stdm(law)                                                      
c          if(law.ge.2001.and.sep.eq.2) stded=6500.                             
        endif                                                                   
      endif                                                                     
c Standard deductions for dependents                                            
      if(law.ge.1987.and.d(105).gt.0.0d0) stded = stdd(law)                  
c Itemized Deductions                                                           
      xitded = 0.                                                               
      agix = max(0.d0,agi)                                                      
      if(c(26).gt.0.and.c(30).gt.0.and.law.le.2017) then              
        if(law.le.1990) then                                                    
           xitded = max(0.d0,c(24) - d(50))                             
        else                                                                    
           xitded = max(0.d0,                                                   
     &     (c(30) - d(50))*c(24)/c(30))                       
        endif                                                                   
      endif                                                                     
      if(law.ge.2018) then                                                      
c 2018+ itemized deductions                                                     
         stmisc = max(0.0d0,d(63)-.02*agix)                                  
         edical = max(0.0d0,d(47)+d(48)+d(49)-.1*agix)                 
         stat  = d(51)+d(54)                                              
         sttax = min(10000.d0/sep,d(51)+d(50)+d(54))                   
         xitded = c(30)-c(20)+edical+stat+stmisc-sttax
c 2018+ limitation                                                              
         if(mst.eq.1) then                                                      
            phase = phites(law)                                                 
         else if(mst.eq.4.or.mst.eq.7) then                                     
            phase = phiteh(law)                                                 
         else                                                                   
            phase = phitem(law)/sep                                             
         endif                                                                  
         if(c(2).gt.phase) then                                            
          dedphs = min(.8*xitded,.03*(c(2)-phase))                         
          xitded = xitded - dedphs                                              
         endif  
      endif  
c reduced itemized deducs for high income taxpayers                             
      if(law.ge.1988.and.law.le.1990)then                                       
        reduce = 0.                                                             
        xover = 0.                                                              
        if(agi.gt.100000..and.agi.le.475000)                                    
     &    xover=(twn(agi-xded(mst),0.0d0,50000.0d0))/50000.                     
        if(agi.gt.475000.and.agi.le.525000)xover=(agi-475000.)/50000.           
        if(agi.gt.525000)xover=2.                                               
        if(law.eq.1988)reduce=xover*.1                                          
        if(law.ge.1989)reduce=xover*.25                                         
        xitded=max(0.0d0,xitded-(xitded*reduce))                                
      endif                                                                     
c Itemized deduction adjustment                                                 
      adjust = 0.                                                               
      if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) phasit=100000.                       
      if(mst.eq.4.or.mst.eq.7) phasit=150000.                                   
      if(mst.eq.2.or.mst.eq.5) phasit=200000.                                   
      if(agi.gt.100000.and.agi.le.475000) then                                  
         procen=max(0.0d0,min(50000.0d0,agi-phasit)/50000.)                     
         adjust = .25*xitded*procen                                             
         xitded = max(0.d0,xitded-adjust)                                      
      else if(agi.gt.475000.and.agi.le.525000) then                             
         procen = (agi-475000.)/50000.                                          
         adjust = .25*xitded*procen                                             
         xitded = max(0.d0,xitded-adjust)                                       
      else if(agi.gt.525000) then                                               
         adjust = .5*xitded                                                     
         xitded = max(0.d0,xitded-adjust)                                       
      endif                                                                     
      deduc=max(stded,xitded)
                                                   
c Exemptions for Dependents ONLY                                                
      if(law.le.1987) then                                                      
         exemp=c(68)*xmp(law)                                              
      else                                                                      
         exemp=d(8)*xmp(law)                                                 
      endif                                                                     
c Taxable Income                                                                
      taxinc=max(0.0d0,agi-deduc-exemp)
      taxy = taxinc                                                             
c 1985-86 IT-201 lines 49-52. Separate federal returns require
c separate NY forms (status 4), with no family adjustment.
c Only a joint return pays the line 52 tax on the adjustment.
      famded = 0.                                                               
      if(mst.eq.2.and.in(law,1985,1986)) then
        if(law.eq.1985) then                                                    
          lowfam(2,7)=1.e20                                                     
          lowfam(2,8)=1.e20                                                     
          if(taxy.le.6000) then                                                 
            famded=max(0.0d0,(.5*taxy)-tablki(lowfam,9,agi,d))               
          else if(taxy.gt.6000.and.taxy.le.36000.) then                         
            famded=tablki(hifam1,7,agi,d)                                    
          endif                                                                 
        else if(law.eq.1986) then                                               
          lowfam(2,7)=1000.                                                     
          lowfam(2,8)=500.                                                      
          if(taxy.le.8000) then                                                 
            famded=max(0.0d0,(.5*taxy)-tablki(lowfam,9,agi,d))               
          else if(taxy.gt.8000.and.taxy.le.38000.) then                         
            famded=tablki(hifam2,9,agi,d)                                    
          endif                                                                 
        endif                                                                   
        if(famded.gt.4000) then                                                 
c           write(*,*)'TAXSIM: ERROR IN NYTAX, FAM. ADJ. > 4,000'                        
         stop 33
        endif                                                                   
        taxinc=max(0.0d0,taxinc-famded)                                         
      endif                                                                     
c  Real Property Tax deduction ONLY for1979 and aged                            
c  This amount is allowed ONLY if you do not claim the                          
c  Real Property Tax Credit                                                     
      reald=0.                                                                  
      if(law.eq.1979.and.d(9).gt.0.) then                                    
        renttx=0.                                                               
        if(d(160).le.300*12)renttx=.25*d(160)                             
        ptax=0.                                                                 
c  estimated value of property tax to keep home w/in property value limit       
        if(d(51).le.2000)ptax=d(51)                                      
        ptax=max(renttx,ptax)                                                   
       if(d(159).lt.5400)then                                                
          reald=0.                                                              
        else if(d(159).ge.5400.and.d(159).lt.7200) then                   
          if(ptax.gt.(.06*d(159)))reald=450.                                 
        else if(d(159).ge.7200.and.d(159).lt.10000) then                  
          if(ptax.gt.(.06*d(159)))reald=300.                                 
        else if(d(159).ge.10000.and.d(159).lt.12000) then                 
          if(ptax.gt.(.07*d(159)))reald=250.                                 
        else if(d(159).ge.12000) then                                        
          reald=0.                                                              
        endif 
      taxinc=max(0.0d0,taxinc-reald)                                            
      endif                                                                    
                                              
c ------------------                                                            
c     New York State tax calculation                                            
c     marital status for tax rates schedules                                    
      if(mst.eq.1.or.mst.eq.3.or.mst.eq.6)mri=1                                 
      if(mst.eq.4.or.mst.eq.7)mri=2                                             
      if(mst.eq.2.or.mst.eq.5)mri=3                                             
c     The state maximum tax rates were reduced year by year                     
      do 998 i=1,15                                                             
      do 997 j=1,2                                                              
        tab(j,i)=tb(j,i)                                                        
997   continue                                                                  
998   continue                                                                  
      if(law.eq.1977) then                                                      
        tab(2,13)=14.d0                                                         
        tab(2,14)=15.d0                                                         
        tab(2,15)=15.d0                                                         
      else if(law.eq.1978) then                                                 
        tab(2,13)=14.d0                                                         
        tab(2,14)=14.d0                                                         
        tab(2,15)=15.d0                                                         
      else if(law.ge.1979.and.law.le.1984) then                                 
        tab(2,13)=14.d0                                                         
        tab(2,14)=14.d0                                                         
        tab(2,15)=14.d0                                                         
      else if(law.eq.1985) then                                                 
        tab(2,13)=13.75d0                                                       
        tab(2,14)=13.75d0                                                       
        tab(2,15)=13.75d0                                                       
      endif                                                                     
      do 1000 i=1,7                                                             
      do  999 j=1,2                                                             
        tab04m(j,i)=tb04m(j,i)                                                  
        tab04s(j,i)=tb04s(j,i)                                                  
        tab04h(j,i)=tb04h(j,i)                                                  
999   continue                                                                  
1000  continue                                                                  
      if(law.eq.2005) then                                                      
        tab04s(2,6)=7.25d0                                                      
        tab04m(2,6)=7.25d0                                                      
        tab04h(2,6)=7.25d0                                                      
      endif                                                                     
      if(law.le.1985) then                                                      
       call look(tab,taxinc,15,n,statax,1.0d00,0.0d0,rt,d)                   
      else if(law.eq.1986) then                                                 
       call look(tab86,taxinc,13,n,statax,1.0d00,0.0d0,rt,d)                 
      else if(law.eq.1987) then                                                 
       if(mri.eq.1)                                                             
     & call look(tab87s,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)                 
       if(mri.eq.2)                                                             
     & call look(tab87h,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)                 
       if(mri.eq.3)                                                             
     & call look(tab87m,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)                 
      else if(law.eq.1988) then                                                 
       if(mri.eq.1)                                                             
     & call look(tab88s,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)                 
       if(mri.eq.2)                                                             
     &  call look(tab88h,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.3)                                                             
     &  call look(tab88m,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)                
      else if(law.ge.1989.and.law.le.1994) then                                 
       if(mri.eq.1)                                                             
     &  call look(tab89s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.2)                                                             
     &  call look(tab89h,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.3)                                                             
     &  call look(tab89m,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
      else if(law.eq.1995) then                                                 
       if(mri.eq.1)                                                             
     &  call look(tab95s,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.2)                                                             
     &  call look(tab95h,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.3)                                                             
     &  call look(tab95m,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)                
      else if(law.eq.1996) then                                                 
       if(mri.eq.1)                                                             
     &  call look(tab96s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.2)                                                             
     &  call look(tab96h,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.3)                                                             
     &  call look(tab96m,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
      else if(law.ge.1997.and.law.le.2002) then                                 
       if(mri.eq.1)                                                             
     &  call look(tab97s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.2)                                                             
     &  call look(tab97h,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.3)                                                             
     &  call look(tab97m,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
       else if(law.eq.2003) then                                                
       if(mri.eq.1)                                                             
     &  call look(tab03s,taxinc,6,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.2)                                                             
     &  call look(tab03h,taxinc,6,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.3)                                                             
     &  call look(tab03m,taxinc,6,n,statax,1.0d00,0.0d0,rt,d)                
      else if(law.ge.2004.and.law.le.2005) then                                 
       if(mri.eq.1)                                                             
     &  call look(tab04s,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.2)                                                             
     &  call look(tab04h,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.3)                                                             
     &  call look(tab04m,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)                
      else if(law.ge.2006.and.law.le.2008) then                                 
       if(mri.eq.1)                                                             
     &  call look(tab06s,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.2)                                                             
     &  call look(tab06h,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.3)                                                             
     &  call look(tab06m,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)
      else if(law.ge.2009.and.law.le.2011) then                                 
       if(mri.eq.1)                                                             
     &  call look(tab09s,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.2)                                                             
     &  call look(tab09h,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)                
       if(mri.eq.3)                                                             
     &  call look(tab09m,taxinc,7,n,statax,1.0d00,0.0d0,rt,d)                
      else if(law.ge.2012.and.law.le.2017) then                                 
       if(mri.eq.1)                                                             
     &  call look(tab12s,taxinc,8,n,statax,aif12(law),0.0d0,rt,d)            
       if(mri.eq.2)                                                             
     &  call look(tab12h,taxinc,8,n,statax,aif12(law),0.0d0,rt,d)            
       if(mri.eq.3)                                                             
     &  call look(tab12m,taxinc,8,n,statax,aif12(law),0.0d0,rt,d)            
      else if(law.ge.2018.and.law.le.2020) then                                 
       do 2019 i = 1,2                                                          
       do 2018 j = 1,8                                                          
         if(mri.eq.1) then                                                      
            tab18(i,j) = tab18s(i,j)                                            
         else if(mri.eq.2) then                                                 
            tab18(i,j) = tab18h(i,j)                                            
         else if(mri.eq.3) then                                                 
            tab18(i,j) = tab18m(i,j)                                            
         endif                                                                  
         if(law.eq.2019) then                                                   
           tab18(2,5) = 6.21d0                                                  
           tab18(2,6) = 6.49d0                                                  
         endif                                                                  
         if(law.eq.2020) then                                                   
           tab18(2,5) = 6.09d0                                                  
           tab18(2,6) = 6.41d0                                                  
         endif                                                                  
2018   continue                                                                 
2019   continue                                                                 
       call look(tab18,taxinc,8,n,statax,1.0d00,0.0d0,rt,d)                  
      else if(law.eq.2021) then                                                 
       do 2022 i = 1,2                                                          
       do 2021 j = 1,10                                                         
         if(mri.eq.1) then                                                      
            tab21(i,j) = tab21s(i,j)                                            
         else if(mri.eq.2) then                                                 
            tab21(i,j) = tab21h(i,j)                                            
         else if(mri.eq.3) then                                                 
            tab21(i,j) = tab21m(i,j)                                            
         endif                                                                  
2021   continue                                                                 
2022   continue                                                                 
       call look(tab21,taxinc,10,n,statax,1.0d00,0.0d0,rt,d)                 
      else if(law.ge.2022) then 
       call look(tab22(1,1,mri),taxinc,9,n,statax,1.d0,0.d0,rt,d)
      endif                                                                     
      if(law.ge.1989.and.law.le.2005) then                                      
        if(agi.gt.100000.and.agi.le.150000) then                                
         if(law.le.2002) then                                                   
          statax = statax +(taxinc * rt - statax) *(agi-100000.)/50000.         
         else                                                                   
          if((mri.eq.1.and.taxinc.le.100000).or.                                
     &       (mri.eq.2.and.taxinc.le.125000).or.                                
     &       mri.eq.3)                                                          
     &statax = statax +(taxinc *.0685 - statax) *(agi-100000.)/50000.           
          if(mri.eq.1.and.taxinc.gt.100000)                                     
     &     statax = statax +397. *(agi-100000.)/50000.                          
          if(mri.eq.2.and.taxinc.gt.125000)                                     
     &     statax = statax +563. *(agi-100000.)/50000.                          
          endif                                                                 
        else if(agi.gt.150000.) then                                            
         if(law.le.2002) then                                                   
          statax = taxinc *rt                                                   
         else                                                                   
          if(agi.le.500000) then                                                
c                                                                               
           if((mri.eq.1.and.taxinc.le.100000).or.                               
     &        (mri.eq.2.and.taxinc.le.125000).or.                               
     &        (mri.eq.3.and.taxinc.le.150000)) statax = taxinc * .0685          
c                                                                               
           if(mri.eq.1.and.taxinc.gt.100000)                                    
     &     statax = 397.+ statax +(taxinc * .075 - statax-397.)                 
     &   *min(50000.0d0,agi - 150000.)/50000.                                   
          if(mri.eq.2.and.taxinc.gt.125000)                                     
     &     statax = 563.+ statax +(taxinc * .075 - statax-563.)                 
     &   *min(50000.0d0,agi - 150000.)/50000.                                   
          if(mri.eq.3.and.taxinc.gt.150000)                                     
     &     statax = 794.+ statax +(taxinc * .075 - statax-794.)                 
     &   *min(50000.0d0,agi - 150000.)/50000.                                   
c                                                                               
         else                                                                   
           statax = taxinc * .077                                               
         endif                                                                  
        endif                                                                   
       endif                                                                    
      endif
      if(law.ge.2006.and.law.le.2008) then                                      
          if(agi.gt.100000.and.agi.le.150000) then                              
            excess = taxinc * rt - statax                                       
            ratio = min(50000.0d0,agi-100000)/50000                             
            statax = statax + ratio * excess                                    
         else if(agi.gt.150000) then                                            
            statax = taxinc * rt                                                
         endif                                                                  
      endif                                                                     
      if(law.ge.2009.and.law.le.2011) then                                      
        if(agi.gt.100000.and.agi.le.150000) then                                
c tax computation worksheet 1                                                   
           excess = taxinc * .0685 - statax                                     
           ratio = min(50000.0d0,agi-100000)/50000                              
           statax = statax + ratio * excess                                     
        else if(agi.gt.150000.and.agi.le.500000) then                           
            if(mri.eq.3) then                                                   
               if(taxinc.le.300000) then                                        
c tax computation worksheet 2                                                   
                 statax = taxinc * .0685                                        
               else                                                             
c tax computation worksheet 3                                                   
                 excess = taxinc * .0785 - statax - 794                         
                 ratio = min(50000.0d0,agi-300000)/50000                        
                 statax = statax + ratio * excess + 794                         
               endif                                                            
            else if (mri.eq.1) then                                             
               if(taxinc.le.200000) then                                        
                 statax = taxinc * .0685                                        
               else                                                             
                 excess = taxinc * .0785 - statax - 397                         
                 ratio = min(50000.0d0,agi-300000)/50000                        
                 statax = statax + ratio * excess + 397                         
               endif                                                            
            else if (mri.eq.2) then                                             
               if(taxinc.le.250000) then                                        
                 statax = taxinc * .0685                                        
               else                                                             
                 excess = taxinc * .0785 - statax - 563                         
                 ratio = min(50000.0d0,agi-300000)/50000                        
                 statax = statax + ratio * excess + 563                         
               endif                                                            
            endif                                                               
        else if(agi.gt.500000.and.agi.le.550000) then                           
            if(mri.eq.3) then                                                   
               if(taxinc.le.300000) then                                        
c tax computation worksheet 4                                                   
                 excess = taxinc * .0897 - statax - 794                         
                 ratio = min(50000.0d0,agi-500000)/50000                        
                 statax = statax + ratio * excess + 794                         
               else                                                             
c tax computation worksheet 5                                                   
                 excess = taxinc * .0897 - statax - 3794                        
                 ratio = min(50000.0d0,agi-500000)/50000                        
                 statax = statax + ratio * excess + 3794                        
               endif                                                            
            else if (mri.eq.1) then                                             
               if(taxinc.le.200000) then                                        
                 excess = taxinc * .0897 - statax - 397                         
                 ratio = min(50000.0d0,agi-500000)/50000                        
                 statax = statax + ratio * excess + 397                         
               else                                                             
                 excess = taxinc * .0897 - statax - 2397                        
                 ratio = min(50000.0d0,agi-200000)/50000                        
                 statax = statax + ratio * excess + 2397                        
               endif                                                            
            else if (mri.eq.2) then                                             
               if(taxinc.le.250000) then                                        
                 excess = taxinc * .0897 - statax - 563                         
                 ratio = min(50000.0d0,agi-500000)/50000                        
                 statax = statax + ratio * excess + 563                         
               else                                                             
                 excess = taxinc * .0897 - statax - 3063                        
                 ratio = min(50000.0d0,agi-250000)/50000                        
                 statax = statax + ratio * excess + 3063                        
               endif                                                            
            endif                                                               
        else if(agi.gt.550000) then                                             
c tax computation worksheet 6                                                   
            statax = taxinc * .0897
        endif                                                                   
      endif                                                                     
      if(in(law,2012,2020)) then
       if(mst.eq.2.or.mst.eq.5) then                                            
c w/s 1-4 for MARRIED filing jointly                                            
        if((agi.gt.100000*aif12(law).and.agi.le.2000000*aif12(law)).            
     &  and.taxinc.le.150000*aif12(law)) then 
c tax computation worksheet 1                                                   
          if(agi.ge.100000*aif12(law)+50000) then                               
             statax = taxinc * rtmax(0,law)
          else                                                                  
             excess = taxinc * rtmax(0,law) - statax                            
             ratio = min(50000.0d0,agi-100000*aif12(law))/50000                 
             statax = statax + ratio * excess
          endif                                                                 
        else if((agi.gt.150000*aif12(law).and.agi.le.2000000*aif12(law))        
     &.and.(taxinc.gt.150000*aif12(law).and.taxinc.le.300000*aif12(law))        
     &          ) then                                                          
c tax computation worksheet 2                                                   
               if(agi.ge.150000*aif12(law)+50000) then                          
                 statax = taxinc * rtmax(1,law)                                 
               else                                                             
                 excess = taxinc * rtmax(1,law) - statax - add12(1,law)         
                 ratio = min(50000.0d0,agi-150000*aif12(law))/50000             
                 statax = statax + ratio * excess + add12(1,law)                
               endif                                                            
        else if((agi.gt.300000*aif12(law).and.agi.le.2000000*aif12(law))        
     &  .and.taxinc.gt.300000*aif12(law)) then                                  
c tax computation worksheet 3                                                   
               if(agi.ge.300000*aif12(law)+50000) then                          
                 statax = taxinc * rtmax(2,law)                                 
               else                                                             
                 excess = taxinc * rtmax(2,law) - statax - add12(2,law)         
                 ratio = min(50000.0d0,agi-150000)/50000                        
                 statax = statax + ratio * excess + add12(2,law)                
               endif                                                            
        else if(agi.gt.2000000*aif12(law)) then                                 
c tax computation worksheet 4                                                   
               if(agi.ge.200000*aif12(law)+50000) then                          
                 statax = taxinc * rtmax(3,law)                                 
               else                                                             
                 ratio = min(50000.0d0,agi-150000)/50000                        
                 if(taxinc.le.150000*aif12(law)) then                           
                   excess = taxinc*rtmax(3,law)-statax-add12(1,law)             
                   statax = statax + ratio * excess + add12(1,law)              
                 else if(taxinc.gt.150000*aif12(law).and.                       
     &                   taxinc.lt.300000*aif12(law)) then                      
                   excess = taxinc*rtmax(3,law)-statax-add12(2,law)             
                   statax = statax + ratio * excess + add12(2,law)              
                 else if(taxinc.gt.300000*aif12(law)) then                      
                   excess = taxinc*rtmax(3,law)-statax-add12(3,law)             
                   statax = statax + ratio * excess + add12(3,law)              
                 endif                                                          
               endif                                                            
        endif                                                                   
       else if(mst.eq.1.or.mst.eq.3.or.mst.eq.6) then                           
c w/s 5-7 for Singles and MARRIED filing separately                             
        if((agi.gt.100000*aif12(law).and.agi.le.1000000*aif12(law)).and.        
     &  taxinc.le.200000*aif12(law)) then                                       
c tax computation worksheet 5                                                   
               if(agi.ge.100000*aif12(law)+50000) then                          
                 statax = taxinc * rtmax(1,law)                                 
               else                                                             
                 ratio = min(50000.0d0,agi-100000*aif12(law))/50000             
                 excess = taxinc * rtmax(1,law) -statax
                 statax = statax + ratio * excess                               
        endif                                                            
        else if((agi.gt.200000*aif12(law).and.agi.le.1000000*aif12(law))        
     &  .and.taxinc.gt.200000*aif12(law)) then                                  
c tax computation worksheet 6                                                   
               if(agi.ge.250000) then                                           
                 statax = taxinc * rtmax(2,law)                                 
               else                                                             
                 ratio = min(50000.0d0,agi-100000*aif12(law))/50000             
                 excess = taxinc * rtmax(2,law) -statax - add12(4,law)          
                 statax = statax + ratio * excess  + add12(4,law)               
               endif                                                            
        else if(agi.gt.1000000*aif12(law)) then
                                 
c tax computation worksheet 7                                                   
               if(agi.ge.100000*aif12(law) + 500000) then                       
                 statax = taxinc * rtmax(3,law)
               else      
                 ratio = min(50000.0d0,agi-100000*aif12(law))/50000             
                 if(taxinc.le.200000*aif12(law)) then                           
                   excess = taxinc * rtmax(3,law) -statax - add12(4,law)  
                   statax = statax + ratio * excess  + add12(4,law)             
                 else                                                           
                   excess = taxinc * rtmax(3,law) -statax - add12(5,law)        
                   statax = statax + ratio * excess  + add12(5,law)             
                 endif                                                          
               endif                                                            
                                                                                
        endif                                                                   
       else                                                                     
c w/s 8-9 for Head of Households                                                
        if((agi.gt.100000*aif12(law).and.agi.le.1500000*aif12(law)).            
     &  and.taxinc.le.250000*aif12(law)) then                                   
c tax computation worksheet 8                                                   
               if(agi.ge.100000*aif12(law)+50000) then                          
                 statax = taxinc * rtmax(1,law)                                 
               else                                                             
                 ratio = min(50000.0d0,agi-100000*aif12(law))/50000             
                 excess = taxinc * rtmax(1,law) -statax                         
                 statax = statax + ratio * excess                               
               endif                                                            
        else if((agi.gt.250000*aif12(law).and.agi.le.1500000*aif12(law))        
     &  .and.taxinc.gt.250000*aif12(law))  then                                 
c tax computation worksheet 9                                                   
               if(agi.ge.250000*aif12(law)+50000) then                          
                 statax = taxinc * rtmax(2,law)                                 
               else                                                             
                 ratio = min(50000.0d0,agi-100000*aif12(law))/50000             
                 excess = taxinc * rtmax(2,law) -statax - add12(6,law)          
                 statax = statax + ratio * excess + add12(6,law)                
               endif                                                            
        else if(agi.gt.1500000*aif12(law))  then                                
c tax computation worksheet 10                                                  
               if(agi.ge.1500000*aif12(law)+50000) then                         
                 statax = taxinc * rtmax(3,law)                                 
               else                                                             
                 ratio = min(50000.0d0,agi-100000*aif12(law))/50000             
                 if(taxinc.le.250000) then                                      
                   excess = taxinc * rtmax(3,law) -statax - add12(6,law)        
                   statax = statax + ratio * excess + add12(6,law)              
                 else                                                           
                   excess = taxinc*rtmax(3,law)-statax-add12(7,law)             
                   statax = statax + ratio * excess + add12(7,law)              
                 endif                                                          
               endif                                                            
        endif                                                                   
       endif                                                                    
      endif                                                                     
      if(law.eq.2021) then 
         call nytax21(d,agi,taxinc,mri,statax)
      elseif(law.eq.2022) then 
         call nytax22x(agi,taxinc,mri,statax)
      elseif(law.ge.2023) then
         call nytax23(agi,taxinc,mri,statax,tab23)
      endif
c IT-201 line 52 tax on the joint family adjustment
      famtax = 0.                                                               
      if(famded.gt.0)                                                           
     & call look(famtab,famded,4,n,famtax,1.0d00,0.0d0,frt,d)                
      statax = statax + famtax    
c Maximum Tax on personal service income  ONLY for 1978-1986                    
      save = 0.                                                                 
      if(law.ge.1978.and.law.le.1986) then                                      
c     psinc - personal service income                                           
        psinc = max(d(94),d(11)+d(17)+d(20)+d(72)+               
     &  .3*(d(75)+d(79)-d(80)),0.0d0)                                  
        psinc = max(0.0d0,psinc-d(26)-c(12)-c(14))                 
c                                                                               
        percen = 0.                                                             
        if(agi.gt.0) percen = min(1.d0,psinc/agi)                               
c     pstinc - Personal Service Taxable income                                  
        pstinc=percen*taxy   
        pstinc=max(0.0d0,pstinc-max(d(81),c(36)))
c     subtract the 'extra' tax on personal income over a certain level          
        if(law.eq.1978.or.law.eq.1979) then                                     
          call look(max78,pstinc,3,n,save,1.0d00,0.0d0,psrt,d)               
        else if(law.eq.1980) then                                               
          call look(max80,pstinc,4,n,save,1.0d00,0.0d0,psrt,d)               
        else if(law.ge.1981.and.law.le.1984) then                               
          call look(max81,pstinc,5,n,save,1.0d00,0.0d0,psrt,d)               
        else if(law.eq.1985) then                                               
          call look(max85,pstinc,6,n,save,1.0d00,0.0d0,psrt,d)               
        else if(law.eq.1986) then                                               
          call look(max86,pstinc,6,n,save,1.0d00,0.0d0,psrt,d)               
        endif                                                                   
      endif                                                                     
      statax = statax - save
c     1987-1988 the maximum tax on personl service income is replaced           
c     with an extra tax on unearned income                                      
      unytax = 0.                                                               
      if(law.eq.1987.or.law.eq.1988) then                                      
c TSB-M-87(12)I: NYAGI less earned income, capital gain net income,
c employer pensions, IRAs and alimony; rents and other property
c income (d79) stay in
        unearn=max(0d0,d(12)+d(14)+d(79)+d(82))
c     unearned income also includes certain lump sum distributions, but         
c       can't measure                                                           
        if(law.eq.1987)pcent=.03                                                
        if(law.eq.1988)pcent=.02                                                
        if((agi.lt.200000.and.sep.ne.2).or.                                     
     &     (agi.lt.150000.and.sep.eq.2)) then                                   
          unytax=(max(0.0d0,(agi - 100000.d0/sep))/100000.)*                    
     &    pcent*unearn                                                          
        else if((agi.ge.200000.and.sep.ne.2).or.                                
     &          (agi.ge.150000.and.sep.eq.2)) then                              
          unytax=pcent*unearn                                                   
        endif                                                                   
        statax = statax + unytax
      endif                                                                     
c WHO MUST FILE? ------------------------                                       
c before 1986                                                                   
      if((law.le.1985).and.                                                     
     & (agi.le.2500*d(7)*sep.or.agi.le.exemp))statax = 0.                    
c for 1986                                                                      
      if((law.eq.1986).and.                                                     
     & ((mst.ne.1.and.agi.le.8000.0d0).or.                                      
     &  (mst.eq.1.and.agi.le.4000.0d0)).or.                                     
     & (agi.le.exemp)) statax = 0.                                              
c for 1987                                                                      
      if((law.eq.1987).and.                                                     
     & ((mst.eq.1.and.int(d(105)).eq.1.and.agi.le.2800.).or.                 
     &  (mst.eq.1.and.int(d(105)).ne.1.and.agi.le.3600.).or.                 
     &  (mst.eq.3.or.mst.eq.6.and.agi.le.2650.0d0).or.                          
     &  ((mst.eq.2.or.mst.eq.4.or.mst.eq.5).and.agi.le.4000.0d0)))              
     &  statax = 0.                                                             
c for 1988 +                                                                    
      if(law.ge.1988) then                                                      
        if(int(d(105)).ne.1.and.agi.le.4000.) statax = 0.                    
        if((int(d(105)).eq.1).and.                                           
     &     (((law.ge.1988.and.law.le.1995).and.agi.le.2800.0d0).or.             
     &      (law.eq.1996.and.agi.le.2900.0d0).or.                               
     &      (law.ge.1997.and.agi.le.3000.0d0)))                                 
     &  statax = 0.                                                             
      endif
      taxbc = statax
c CREDITS                                     
c     household credit: not refundable.                                         
      hcred=0.                                                                  
      hhsep86=.false.
      childless21=.false.
      if(law.eq.2021.and.sep.eq.1) childless21=numlt(19,d).eq.0
      if(childless21) call ny21eiclines(d,c,extnd,nyearn,nyagi)
      fedagi = c(2)                                                        
      if(int(d(105)).ne.1) then                                              
         if(law.ge.1978.and.law.le.1985) then                                    
            hcred=(tablki(htab1,5,fedagi,d)
     &            +xif(law.ge.1982,5.0d0))/sep         
         else if(law.ge.1986.and.mst.eq.6.and.x(4).eq.6) then
c The per-person schedule began in 1986. Federal AGI replaced
c New York AGI in 1987 (TSB-M-87(9)I).
            if(law.eq.1986) then
c IT-220 needs the real property credit calculated below.
               hhsep86=.true.
            else
               hhagi=fedagi
c 2020 IT-201 Table 3, Note 4 includes the A-011 UI add-back.
               if(law.eq.2020) hhagi=agieic
               hcred=hhsepny(law,hhagi,2+int(d(8)),hhca)
            endif
         else if(law.ge.1986.and.law.le.1989) then
            if(mst.eq.1) then                                                     
               hcred = tablki(htabs,7,fedagi,d)                                 
            else                                                                  
               hcred = (tablki(htabm,9,fedagi,d)                               
     &        +(c(68)-1)*tablki(htabd,4,fedagi,d))/sep
            endif                       
         else if(in(law,1990,2016)) then 
            if(mst.eq.1) then
              ex=max(0.d0,fedagi-10000.d0)
              hcred=max(0.d0,15.d0-ex/500.d0)
            else
              ex=max(0.d0,fedagi-15000.d0)
              hcred=(max(0.d0,30.d0-ex/500.d0)*c(68)/sep)
            endif
         else if(law.ge.2017) then
c IT-201 line 40 also offsets IT-215. Use the same filed FAGI
c and inclusive table band for both credits, even at zero EIC.
            if(childless21) then
              fedagi=nyagi
              ih=merge(1,2,mst.eq.1)
              ib=1+count(fedagi.gt.hhca(1,1:8,ih))
              hcred=hhca(2,ib,ih)
            elseif(mst.eq.1) then
              hcred=tablki(hhca(1,1,1),9,c(2),d)
            else
              hcred=tablki(hhca(1,1,2),9,c(2),d)/sep
            endif
            if(mst.ne.1) then
              numex=int(d(7)+d(8))-1
c IT-201 household credit table 2: each extra person adds $15 up to
c $20,000, $10 up to $25,000 and $5 up to $32,000 ("but not over")
              if(fedagi.le.20000d0) then
                 hcred=hcred+15*numex/sep
              elseif(fedagi.le.25000d0) then
                 hcred=hcred+10*numex/sep
              elseif(fedagi.le.32000d0) then
                 hcred=hcred+5*numex/sep
              endif
            endif
         endif                                                                 
      endif
      hcred=min(hcred,statax)
      statax = max(0.0d0,statax - hcred)
c     ENERGY credit - non refundable
      encred=0.                                                                 
      if(law.eq.1984.or.law.eq.1985)encred=min(d(38),2750.0d0)               
      statax = max(0.0d0,statax - encred)
c CHILD and Dependent Care is refundable in 1977 only and                       
c beginning with tax year 1996                                                  
      if(law.eq.1977) chcr=.2*c(176)                                       
      if(law.gt.1977.and.law.le.1995) chcr=min(statax,.2*c(176))           
      if(law.eq.1996) then                                                      
         chcr = c(176)*tablki(chld96,12,agi,d)                           
      else if(law.eq.1997) then                                                 
         if(agi.le.10000.) then                                                  
            percen = .6                                                           
         else if(agi.gt.10000.and.agi.lt.14000.) then                            
            percen = .595 - .0001*(agi - 10100.)                                  
         else                                                                    
            percen = .2                                                           
         endif                                                                   
         chcr = c(176)*percen                                               
      elseif(law.eq.1998) then                                                 
         if(agi.le.17000.) then                                                  
            percen = 1.                                                           
         else if(agi.gt.17000.and.agi.lt.30000.) then                            
            percen = .997 - .0000615*(agi - 17100.)                               
         else                                                                    
            percen = .2                                                           
         endif                                                                   
         chcr = c(176)*percen                                               
      elseif(law.eq.1999) then                                                  
         if(agi.le.35000.) then                                                  
            percen = 1.                                                           
         else if(agi.gt.35000.and.agi.lt.50000.) then                            
            percen = .997 - .00005*(agi - 35100.)                                 
         else                                                                    
            percen = .2                                                           
         endif                                                                   
         chcr = c(176)*percen                                               
      elseif(in(law,2000,2005)) then                                                  
         if(agi.le.25000.) then                                                  
            percen = 1.1                                                          
         else if(agi.gt.25000.and.agi.lt.40000.) then                            
            percen = 1.1 - .0000066*(agi - 25000.)                                
         else if(agi.ge.40000.and.agi.lt.50000.) then                            
            percen = 1.                                                           
         else if(agi.ge.50000.and.agi.lt.65000.) then                            
            percen = 1. - .000053*(agi - 50000.)                                  
         else if(agi.ge.65000d0.and.law.ge.2018) then 
            percen = .6d0
         else                                                                    
            percen = .2                                                           
         endif   
         chcr = c(176)*percen*c(73)
      elseif(law.ge.2006) then
         if(law.ge.2018) then 
c IT-216 line 10 table (on federal AGI, line 9): .35 to $15,000,
c less .01 for each $2,000 or part over $15,000, not below .20
            phaseout=.01*ceil((c(2)-15000)/2000)
            chr=max(.20d0,min(.35d0,.35d0-phaseout))
         elseif(law.le.2017) then
c IT-216 line 10 (2006-2017): decimal from the Table for line 10 on
c federal AGI (line 9): .35 up to $15,000, .01 less for each $2,000
c over $15,000, not less than .20.
            chr=max(.20d0,.35d0-.01d0*ceil(max(0d0,fedagi-15d3)/2d3))
         endif
         if(law.le.2017) then 
            ndep=min(2,numlt(13,d))
         elseif(law.ge.2018) then 
c IT-216 line 5: 9,000 if five or more qualifying persons
            ndep=min(5,numlt(13,d))
         endif        
         chcrmax=chcrm(ndep)
         chcrmin=min(c(205),d(64))
         if(d(7).gt.1) chcrmin=min(chcrmin,c(206))
         frac=twn(1.1d0-.000005*twn(agi-25000d0,0d0,40000d0),0d0,.9d0)
         excess=twn(agi-25000d0,0d0,40000d0)
         if(law.le.2017) then 
c IT-216 line 13 (2006-2017) on New York AGI: 1.10 up to $25,000,
c down to 1.00 at $40,000, 1.00 to $50,000, down to .20 at $65,000.
            if(agi.lt.40000d0) then
               frac=1d0+.1d0*twn(40000d0-agi,0d0,15000d0)/15000d0
            else
               frac=.2d0+.8d0*twn(65000d0-agi,0d0,15000d0)/15000d0
            endif
         else
c IT-216 line 13: NYS child and dependent care credit limitation table
            frac=pnycdc(agi)
         endif
         chcr=min(chcrmax,chcrmin)*frac*chr
         if(sep.eq.2) chcr=0
      endif           
      if(law.eq.1977.or.law.ge.1996) then                                       
         statax = statax - chcr                                                 
      else                                                                      
         statax = max(0.0d0,statax - chcr)                                      
      endif
c Real Property Tax Credit - refundable                                         
c elderly have bigger deductions.                                               
      if(law.le.1980) then                                                      
        ptax=.25*d(160)+.5*d(51)                                          
      else                                                                      
        ptax=.25*d(160)+d(51)                                             
      endif                                                                     
      pcred=0.d0                         
      hy = max(0d0,c(2)+d(91)-c(79)+d(41))                                       
      if(law.ge.1978.and.law.le.1980.and.hy.le.12000.d0) then                   
       if(law.eq.1979.and.reald.gt.0.d0) then                                   
        pcred = 0.d0                                                            
       else                                                                     
        if(d(9).lt.1.d0) then                                                
          pmax=tablki(pmxt78,4,hy,d)                                         
          pcred=twn(ptax-(hy*tablki(ptab78,4,hy,d)),0.0d0,pmax)              
        else if(d(9).gt.0.d0) then                                           
          pmax=tablki(emax78,4,hy,d)                                         
          pcred=twn(ptax-(hy*tablki(etab78,4,hy,d)),0.0d0,pmax)              
        endif                                                                   
       endif                                                                    
      else if(law.eq.1981.and.hy.le.13500.d0) then                              
        if(d(9).lt.1.d0) then                                                
          pmax=45.d0                                                            
          pcred=twn(ptax-(hy*tablki(ptab81,4,hy,d)),0.0d0,pmax)              
        else if(d(9).gt.0.d0) then                                           
          pmax=tablki(emax81,3,hy,d)                                         
          pcred=twn(ptax-(hy*tablki(etab81,5,hy,d)),0.0d0,pmax)              
        endif                                                                   
      else if(law.ge.1982.and.law.le.1984.and.hy.le.16000.d0) then              
        if(d(9).lt.1.d0) then                                                
          pmax=45.d0                                                            
        else if(d(9).gt.0.d0) then                                           
          if(hy.le.7200.d0) pmax=250.d0                                         
          if(hy.gt.7200.d0) pmax=100.d0                                         
        endif                                                                   
        pcred=twn(ptax-(hy*tablki(ptab82,5,hy,d)),0.0d0,pmax)
      else if(law.ge.1985.and.hy.le.18000.d0) then                              
       if(d(9).gt.0.d0) pmax=tablki(old,19,hy,d)                          
       if(d(9).lt.1.d0) pmax=tablki(young,19,hy,d)                        
       pcred = max(0.0d0,ptax-hy*tablki(ptab85,8,hy,d))
       if( d(51).gt.0.d0) pcred = twn(.25*pcred,0d0,pmax)                         
       if(d(160).gt.0.d0) pcred = twn( .5*pcred,0d0,pmax)
      endif     
c Schedule B - to be completed by renters                                       
c      if(.25*d(160).gt.350.d0) pcred=0.                                      
      if(law.ge.2010) then 
         if(d(160)/12.gt.450) pcred=0
      endif

      if(hhsep86) then
c 1986 IT-220 lines 1-2, 22 and 24-27. Include the dividend
c exclusion and capital gain deduction, then subtract the separate
c deduction and NY tax after the specified credits.
         hhpref=max(0d0,d(12)-c(4))+c(7)+d(81)
         hhtax=max(0d0,taxbc-chcr-pcred)
         hhmin=max(0d0,hhpref-2500d0-hhtax)
c IT-201 Worksheet II adds minimum taxable income to NY income.
c Line 47 includes federal age exemptions plus the other spouse's
c own exemption when combining the two returns.
         hcred=hhsepny(law,agi+hhmin,1+int(c(68)),hhca)
         hcred=min(hcred,statax)
         statax=statax-hcred
      endif

c New York State earned income credit - refundable                              
      earncr = 0.                                                               
      if(law.ge.1994.and.law.le.1995)                                           
     & earncr = earate(law)*c(59)                                          
      if(law.ge.1996.and.law.le.2019)                                           
     & earncr = max(0.0d0,earate(law)*c(59)-min(hcred,taxbc))
      if(law.ge.2020) then                                                      
        earny = c(37)
        call eiccr(d,law,agieic,earny,eitc,rtbs)
c NY Tax Law 606(d), 607(a): IT-215-I (2021), line 10 worksheet.
c Keep eiccr's eligibility checks (including separate returns).
c Without an EIC child use the pre-ARP age test and the indexed
c 2021 amounts in Rev. Proc. 2020-45 sec. 3.07. Reproduce the two
c IT-215-I lookups (pp. 5-7) at $50 band midpoints. Use earnings
c for phase-in and the higher of earnings and NY recomputed FAGI
c for phase-out. Round the table credit before NY's 30% share.
        if(childless21.and.eitc.gt.0d0) then
          call eicage(2020,d,eicf)
          eicstart=8880d0
          if(mst.eq.2) eicstart=14820d0
          earny=nyearn
          agieic=nyagi
          earnmid=50d0*aint(earny/50d0)+25d0
          highmid=50d0*aint(max(earny,agieic)/50d0)+25d0
          eicbase=min(earnmid,7100d0-max(0d0,highmid-eicstart))
          tabcr=.0765d0*max(0d0,eicbase)
          eitc=eicf*ny21round(tabcr,tabcr)
          if(earny.lt.1d0) eitc=0d0
        endif                                                                   
        earncr = max(0.0d0,earate(law)*eitc-min(hcred,max(0d0,taxbc))) 
        disqy=d(12)+d(14)+d(211)+d(214)+max(0d0,d(213))+
     &         max(0d0,c(6))+max(0d0,c(8))
        if(law.eq.2021.and.disqy.ge.3650) earncr=0
      endif

c College Tuition Credit                                                        
      edcred = 0.                                                               
      if(law.ge.2001) then                                                      
        tuit = d(143)+d(144)                                              
        edcred = min(ed(law),perc(law) * tuit)                                  
        if(tuit.ge.5000.) edcred = .04* edcred                                  
      endif     

c Empire State child credit - refundable                                        
c IT-213 line 4 includes age 17 in 2021. Line 5 still excludes
c ages under 4 and over 16 when individual ages are available.
      nfed = nfedctc(d)
      numctc = min(nfed,numlt(17,d))-numlt(4,d)
      eschcr = 0.d0
      cphase = 110000.d0/sep                                                    
      if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) cphase = 75000.d0                    
c With dependents, d(2) can be head of household on a separate return.
      if(d(3).eq.2) cphase = 55000d0
      ctcred=0.d0                               
      
      if(in(law,2006,2017)) then
c        IT-213 lines 6-8: federal CTC plus additional CTC.
         flin8 = c(81)+c(93)
         alin2 = anint(c(2))
c        Cap the combined credit at the separate-return limit.
c        Match law87's phaseout, including option 88 rounding.
         if(d(3).eq.2) then
            steps = max(0d0,ceil((c(2)-cphase-.01d0)/1000d0))
            flin8 = min(flin8,max(0d0,1000d0*nfed-50d0*steps))
         endif
      else if(in(law,2018,2023).and.numctc.gt.0) then
c        NY decouples from federal CTC beginning in 2018
c        Form IT-213 lines are denoted by flin? variables
c        this code due to mrh
         flin6 = 0.d0
         flin7 = 0.d0
c        Worksheet A for NY Form IT-213, Line 6, by alin? variables
c        Worksheet C for NY Form IT-213, Line 7, by clin? variables
         alin1 = 1000.d0*nfed
         alin2 = c(2)
         if(law.eq.2020) alin2 = alin2+d(82)-c(78)
c        Worksheet A lines 4-6: round the whole-dollar excess up
c        to a multiple of $1,000 before applying the 5% reduction.
         alin2 = anint(alin2)
         alin4 = 1000d0*ceiling(max(0d0,alin2-cphase)/1000d0)
         alin5 = .05d0*alin4
         alin6 = max(0d0,alin1-alin5)
         if(alin6.gt.0.d0) then
c           Part 2 of Worksheet A
            alin7 = c(52)
            alin8 = d(34)+c(53)+c(54)
           if(alin8.ge.alin7) then
               iyes9 = 1
               alin9 = 0.d0
            else
               iyes9 = 0
               alin9 = alin7-alin8
            endif
            if(alin6.gt.alin9) then
               iyes10 = 1
               alin10 = alin9
               flin6 = alin9
            else
               iyes10 = 0
               alin10 = alin6
               flin6 = alin6
            endif
c           Worksheet C
            if(iyes9.eq.1.or.iyes10.eq.1) then
               clin1 = alin6
               clin2 = flin6
               if(clin2.lt.clin1) then
                  clin3 = clin1-clin2
                  earn = d(85)+d(211)+d(212)+d(213)+
     &                 d(86)+d(214)+d(215)+d(17)
                  clin4a = earn
                  clin6 = 0.15d0*max(0.d0,clin4a-3.d3)
                  if(nfed.ge.3) then
c                    handle case with 3+ CTC-eligible children
                     if(clin6.ge.clin3) then
                        flin7 = clin3
                     else
c     ????????????????????? TODO add clin7 formula ?????????????????
c     If clin6 is less than clin3,
c     enter the amount from your federal Schedule 8812, line 25, on clin7
                        clin7 = 0.d0
                        clin8 = max(clin6,clin7)
                        clin9 = min(clin3,clin8)
                        flin7 = clin9
                     endif
                  else
                     flin7 = min(clin3,clin6)
                  endif
               endif
            endif
         endif
         flin8 = flin6+flin7
      endif
c IT-213 lines 9-16: allocate line 8 to NY qualifying children.
c Only the $100 minimum per child is subject to the line 3 limit.
      if(in(law,2006,2023).and.numctc.gt.0) then
         eschcr = .33d0*flin8*numctc/nfed
         if(alin2.le.cphase) eschcr = max(eschcr,100d0*numctc)
      elseif(law.ge.2024) then
         alin1=numctc*1000
         alin5=ctca24(mst)
         alin6=max(0d0,c(2)-alin5)
         alin7=.05*alin6
         if(alin1.gt.alin7) then
            alin8=alin1-alin7
         else
            alin8=0d0
         endif
         alin12=c(52)-c(53)
         if(alin8.gt.alin12) then
            alin13=alin12
         else
            alin13=alin1
         endif
         blin3=max(0d0,alin8-alin13)
         blin4=c(37)
         blin5=max(0d0,blin4-3000d0)
         blin6=.15*max(0d0,blin5)
c need 8812 line25 worksheet for line11
         if(numctc.le.2) then 
            blin7=min(blin3,blin6)
            clin7=alin13+blin7
            clin8=.33d0*clin7
            clin9=numctc*100d0
            eschcr=max(clin8,clin9)
         else
            if(blin6.ge.blin3) then 
               blin7=blin3
            else
c should be number from 8812
               blin7=blin3
            endif
            blin8=max(blin6,blin7)
            blin9=min(blin3,blin8)
            eschcr=.33d0*blin9
         endif
      endif
c Additional Empire State Tax Credit for 2023 https://www.nysenate.gov/legislation/laws/TAX/606
      if(.false.) then 
         if(agi.lt.10000d0) then
             eschcr=2d0*eschcr
         elseif(agi.lt.25000d0) then
             eschcr=1.75d0*eschcr
         elseif(agi.lt.50000d0) then
             eschcr=1.5d0*eschcr
         else
             eschcr=1.25d0*eschcr
         endif
      endif
      if(extnd(30).gt.0) call nyctc18(d,c,law,eschcr)
      ctc=eschcr
      statax = statax - earncr - edcred - eschcr - pcred                        
c Family Tax Relief Credit-refundable-with a dependent under 17 y.o.            
      famref = 0.                                                               
      if((law.ge.2015..and.law.le.2016).and.statax.ge.0.d0.and.                 
     &(agi.ge.40000.d0.and.agi.le.300000.d0).and.nfed.gt.0) then
         famref = 350.d0                                                        
         statax = statax - famref                                               
      endif
      gcred=hcred
c Total Credits                                                                 
      credit = encred+hcred+pcred+earncr+chcr+edcred+eschcr+famref              

c     Other New York State Taxes (for expl,line41 of IT-201 for 1997)           
c     alternative minimum tax:                                                  
c     xtinc- Total New York tax preference items.                               
c there is a difference between 1994 code and 1997 code for 'xtinc' place       
c this diff gives diff in the results for minimum income tax                    
c    ded - specific deduction                                                   
      ded=5000.d0/sep                                                           
      xtinc=max(0.0d0,d(81)+d(83)                                         
     & +d(88)+d(89)+d(116)-ded-statax)
      amt=.06*xtinc                                 
      statax=statax+amt
c https://www.kiplinger.com/taxes/new-york-stimulus-checks
c https://www.tax.ny.gov/pit/empire-child-credit-payments.htm
      if(law.eq.2021.and.d(105).eq.0.) then
        rebate=.25d0*c(59)
        rebate=rebate+ctcred*tablki(rbt22,4,agi,d)
      else
        rebate=0d0
      endif
      if(in(law,2021,2022).and.earncr+ctc.ge.100) then
         rebat1=.25d0*c(59) 
         rebat2=tablki(rebate23,4,ctc,d)*ctc
         rebate=rebatef(rebat1+rebat2,law,2021,2022)
      if(extnd(30).gt.0)          
     & rebate=rebatef(rebat1+rebat2,law,2022,2022)
      else
         rebate=0d0
      endif
      statax=statax-rebate
c the rebate is in v40, as in nytax for 2022 and later
      credit=credit+rebate
      return                                                                    
      end                                                                       
      subroutine nytax21(d,agi,taxinc,mst,statax)
      implicit double precision(a-h,o-z)
      dimension d(255)
      logical wkst1,wkst2,wkst3,wkst4,wkst5,wkst6
      logical wkst7,wkst8,wkst9,wkst10,wkst11
      logical wkst12,wkst13,wkst14,wkst15,wkst16
      logical rin,s,h,j
      namelist/ny21/agi,taxinc,a6,excess,ratio,statax,
     & wkst1,wkst2,wkst3,wkst4,wkst5,wkst6,wkst7,wkst8,
     & wkst9,wkst10,wkst11,wkst12,wkst13,wkst14,wkst15,
     & wkst16,j,h,s,progtax
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)

      mst=d(2)
      if(mst.eq.2) then 
         j=.true.
         h=.false.
         s=.false.
      elseif(mst.eq.4) then 
         h=.true.
         j=.false.
         s=.false.
      else
         s=.true.
         h=.false.
         j=.false.
      endif
      wkst1=j.and.rin(agi,107650d0,25d6).and.taxinc.lt.161550
      wkst2=j.and.rin(agi,16155d1,25d6).and.rin(taxinc,16155d1,3232d2)
      wkst3=j.and.rin(agi,3232d2,25d6).and.rin(taxinc,3232d2,215535d1)        
      wkst4=j.and.rin(agi,2155350d0,25d6).and.rin(taxinc,215535d1,5d6)                                
      wkst5=j.and.rin(agi,5d6,25d6).and.taxinc.gt.5d6
      wkst6=j.and.agi.gt.25d6.and.taxinc.gt.5d6   
     
      wkst7=s.and.rin(agi,107650d0,25d6).and.taxinc.le.215400
      wkst8=s.and.rin(agi,2154d2,25d6).and.rin(taxinc,2154d2,107755d1)
      wkst9=s.and.rin(agi,1077550d0,25d6).and.rin(taxinc,107755d1,5d6)
      wkst10=s.and.rin(agi,5d6,25d6).and.taxinc.gt.5d6
      wkst11=s.and.agi.gt.25d6
      wkst12=h.and.rin(agi,107650d0,25d6).and.taxinc.le.269300
      wkst13=h.and.rin(agi,2693d1,25d6).and.rin(taxinc,2693d2,161645d1)
      wkst14=h.and.rin(agi,161645d1,25d6).and.rin(taxinc,161645d1,5d6)
      wkst15=h.and.rin(agi,5d6,25d6).and.taxinc.gt.5d6
      wkst16=h.and.agi.gt.25d6
 
      a6=-9
      excess=-9
      ratio=-9
      progtax=statax
      if(wkst1) then 
          if(agi.ge.157650d0) then          
              statax = .0597d0*taxinc
          else                                                                  
              excess = .0597d0*taxinc- statax                            
              ratio = min(50000.0d0,agi-107650d0)/50000d0                 
              statax = statax + ratio * excess
          endif                                                
      elseif(wkst2) then 
          if(agi.ge.211550d0) then                          
              statax = .0633d0*taxinc                                  
          else    
              a6=474                                                         
              excess = .0633d0*taxinc - statax - a6         
              ratio = min(50000.0d0,agi-161550)/50000             
              statax = statax + ratio * excess + 474                
          endif                                                            
      elseif(wkst3) then
          if(agi.ge.373200d0) then                          
              statax = .0685d0*taxinc
          else                                                             
              excess = .0685d0*taxinc - statax - 1056         
              ratio = min(50000.0d0,agi-323200d0)/50000d0                        
              statax = statax + ratio * excess + 1056
          endif                                                            
      elseif(wkst4) then 
          if(agi.ge.2205350d0) then                          
              statax = .0965d0*taxinc                                 
          else                                                             
              excess=.0965d0*taxinc-statax-2736d0
              ratio=(agi-2155350)/50000d0
              statax=statax+ratio*excess+2736d0
          endif                                                            
      elseif(wkst5) then
          if(agi.ge.5050000) then                          
              statax = .103d0*taxinc 
          else   
              excess=.103*taxinc-statax-63086d0
              ratio=(agi-5d6)/50000d0
              statax=statax+ratio*excess+63086d0
          endif                                                            
      elseif(wkst6) then
          if(agi.ge.25050000) then                                           
              statax = .109d0*taxinc                                 
          else                                                             
              if(taxinc.le.161550) then 
                  a6=474
              elseif(taxinc.le.323200) then 
                  a6=1056
              elseif(taxinc.le.2155350) then 
                  a6=2736
              elseif(taxinc.le.5d6) then
                  a6=63086
              else
                  a6=95586
              endif
              excess=(agi-25d6)
              ratio=excess/50000
              statax=ratio*excess+statax+a6
          endif                                                            
      elseif(wkst7) then 
          if(agi.ge.157650) then                          
              statax = .0633d0*taxinc 
          else   
              save = .0633d0*taxinc-statax  
              excess=agi-107650                          
              ratio=excess/50000d0
              statax=statax+ratio*save
          endif                                                            
      elseif(wkst8) then 
          if(agi.ge.265400) then
              statax=.0685*taxinc
          else 
              save=.0685*taxinc-statax-526
              excess=agi-215400d0
              ratio=excess/50000d0
              statax=statax+ratio*save+526
          endif
      elseif(wkst9) then 
          if(agi.ge.1127550d0) then  
              statax=.0965*taxinc
          else
              save=.0965d0*taxinc-statax-1646
              excess=agi-1077550
              ratio=excess/50000
              statax=statax+ratio*save+1646
          endif
      elseif(wkst10) then 
          if(agi.ge.5050000) then 
              statax=.103*taxinc
          else
              save=.103*taxinc-statax-31817
              excess=agi-5d6
              ratio=excess/50000
              statax=statax+ratio*save+31817
          endif
      elseif(wkst11) then 
          if(agi.ge.25050) then 
              statax=.109*taxinc
          else
              if(agi.le.215400) then 
                  a6=526
              elseif(agi.le.1077550) then 
                  a6=1646
              elseif(agi.le.5d6) then
                  a6=31817
              else
                  a6=64317
              endif
              save=.109*taxinc-statax-a6
              excess=agi-25d6
              ratio=excess/50000
              statax=statax+ratio*excess+a6
          endif
      elseif(wkst12) then 
          if(agi.ge.157650) then 
              statax=.0633*taxinc
          else
              save=.0633*taxinc-statax
              excess=agi-107650
              ratio=excess/50000
              statax=statax+ratio*save
          endif              
      elseif(wkst13) then 
          if(agi.ge.319300) then 
              statax=.0685*taxinc
          else
              save=.0685*taxinc-statax-742
              excess=agi-269300
              ratio=excess/50000
              statax=statax+ratio*excess+742
          endif
      elseif(wkst14) then 
          if(agi.ge.1666450) then 
              statax=.0965*taxinc
          else
              save=.0965*taxinc-statax-2143
              excess=agi-1616450
              ratio=excess/50000
              statax=statax+ratio*excess+2143
           endif
      elseif(wkst15) then
           if(agi.gt.5050000) then 
              save=.103*taxinc
           else
              save=.103*taxinc-statax-47403
              excess=agi-5d6
              ratio=excess/50000
              statax=statax+ratio*excess+47403
           endif
      elseif(wkst16) then 
           if(agi.ge.25050000) then 
               statax=.109*taxinc
           else
               if(agi.le.269300) then 
                   a6=742
               elseif(agi.le.1616450) then 
                   a6=2143
               elseif(agi.le.5d6) then 
                   a6=47403
               elseif(agi.le.1d20) then 
                   a6=79903
               endif
               save=.109*taxinc-statax-a6
               excess=agi-25d6
               ratio=excess/50000
               statax=statax+ratio*excess+a6
           endif
      endif
      if(int(extnd(30)).eq.1331) write(*,ny21)
      return
      end
