      subroutine nybrackets(law,brk,bps)
      implicit double precision(a-h,o-z)
      dimension brk(7,3),bps(8),indexed(7,3,2012:2017)
      dimension rates(8,2017:2021)
      dimension cut87(7,3),cut88(6,3),cut89(4,3),cut95(3,3)
      dimension cut97(4,3)
c Only the table brackets are needed before 2012. TSB-M-87(10)I
c pp. 2-3 and Summary of 1995-96 Tax Provisions, Table V.
      data cut87/
     & 1000,3000,5000, 7000, 9000,11000,14000,
     & 1200,3400,5600, 7800,10000,12400,15400,
     & 1700,5000,8300,11700,15000,18300,23300/
      data cut88/
     & 3000, 5100, 7300, 9400,12400,17000,
     & 3800, 6000, 8300,10500,13600,18300,
     & 6000,10200,14600,18800,24800,34000/
      data cut89/5500,8000,11000,13000,7500,11000,15000,17000,
     &          11000,16000,22000,26000/
      data cut95/6500,9500,12500,9000,14000,19000,13000,19000,25000/
      data cut97/ 8000,11000,13000,20000,11000,15000,17000,30000,
     &           16000,22000,26000,40000/
c IT-201-I New York State rate schedules, 2012-2017. Each year
c lists single/separate, head of household, then joint/widow(er).
c The first five 2017 cutpoints hold through 2021.
      data indexed/
     &  8000,11000,13000,20000, 75000,200000,1000000,
     & 12000,16500,19500,30000,100000,250000,1500000,
     & 16000,22000,26000,40000,150000,300000,2000000,
     &  8200,11300,13350,20550, 77150,205850,1029250,
     & 12350,16950,20050,30850,102900,257300,1543900,
     & 16450,22600,26750,41150,154350,308750,2058550,
     &  8300,11450,13550,20850, 78400,209250,1046350,
     & 12550,17200,20350,31350,104600,261550,1569550,
     & 16700,22950,27150,41800,156900,313850,2092800,
     &  8400,11600,13750,21150, 79600,212500,1062650,
     & 12700,17450,20650,31800,106200,265600,1594050,
     & 16950,23300,27550,42450,159350,318750,2125450,
     &  8450,11650,13850,21300, 80150,214000,1070350,
     & 12750,17550,20800,32000,106950,267500,1605650,
     & 17050,23450,27750,42750,160500,321050,2140900,
     &  8500,11700,13900,21400, 80650,215400,1077550,
     & 12800,17650,20900,32200,107650,269300,1616450,
     & 17150,23600,27900,43000,161550,323200,2155350/
c Rates in basis points for 2012-17, then 2018-21.
      data rates/
     & 400,450,525,590,645,665,685,882,
     & 400,450,525,590,633,657,685,882,
     & 400,450,525,590,621,649,685,882,
     & 400,450,525,590,609,641,685,882,
     & 400,450,525,590,597,633,685,965/

      brk=65000
      bps=0
      if(law.eq.1987) then
         brk=cut87
         bps=(/200,300,400,500,600,700,800,875/)
      elseif(law.eq.1988) then
         brk(1:6,:)=cut88
         bps(1:6)=(/300,400,500,600,700,800/)
         bps(7)=837.5d0
      elseif(law.eq.1995) then
         brk(1:3,:)=cut95
         bps(1:3)=(/455,555,655/)
         bps(4)=759.375d0
      elseif(law.le.1996) then
         brk(1:4,:)=cut89
         bps(1:4)=(/400,500,600,700/)
         bps(5)=787.5d0
         if(law.eq.1996) bps(5)=712.5d0
      elseif(law.le.2011) then
         brk(1:4,:)=cut97
         bps(1:5)=(/400,450,525,590,685/)
      else
         brk=indexed(:,:,min(law,2017))
         bps=rates(:,max(law,2017))
      endif
      end

      subroutine nytax12(law,mri,agi,ti,taxinc,scale,statax,rt)
      implicit double precision(a-h,o-z)
      common /psubr/ dummy(13),extnd(0:100)
      double precision nyratio
      dimension brk(7,3),bps(8),add12(7,2012:2020)
c Line 6 recapture amounts by year. Worksheets 4, 7 and 10
c list the joint, single/separate and head amounts respectively.
      data add12/
     & 634, 934,1534, 467, 867, 675,1175,
     & 652, 961,1578, 480, 892, 695,1209,
     & 662, 976,1604, 487, 905, 706,1229,
     & 672, 991,1628, 494, 919, 716,1247,
     & 677, 998,1640, 497, 925, 720,1255,
     & 681,1004,1650, 500, 930, 725,1263,
     & 629,1017,1922, 506,1109, 729,1483,
     & 577,1030,2193, 513,1288, 733,1703,
     & 526,1043,2465, 519,1467, 738,1923/

c Use AGI and TI without the dividend marker for thresholds and
c fractions. Apply the rates to TAXSIM's reported taxable income.
      call nybrackets(law,brk,bps)
c Worksheets 1, 5 and 8 start at the fifth head-of-household
c cutpoint. The other starts are the filer's own cutpoints.
      start=brk(5,2)
      bottom=0d0
      base=0d0
      do i=1,7
         upper=brk(i,mri)
         if(ti.le.upper) exit
         base=base+(upper-bottom)*bps(i)
         bottom=upper
      enddo
      rt=bps(i)/1d4
      base=base/1d4
c Each printed schedule base rounds cumulative tax once. Line 39
c uses the schedule from $65,000 or on any worksheet. Preserve
c the continuous approximation in default mode.
      if(int(extnd(88)).eq.1.and.(agi.gt.start.or.ti.ge.65000))
     &   base=anint(base)
      statax=base+(taxinc-bottom)*rt
      if(agi.le.start) return

      cutoff=brk(6,mri)
      top=brk(7,mri)
      if(agi.gt.top) then
c Worksheets 4, 7 and 10 take precedence regardless of income
c on line 2. Each line 6 tier includes its upper endpoint.
         start=top
         k=8
         if(mri.eq.3) then
            add=add12(1,law)
            if(ti.gt.brk(5,3)) add=add12(2,law)
            if(ti.gt.cutoff) add=add12(3,law)
         elseif(mri.eq.1) then
            add=add12(4,law)
            if(ti.gt.cutoff) add=add12(5,law)
         else
            add=add12(6,law)
            if(ti.gt.cutoff) add=add12(7,law)
         endif
      elseif(ti.gt.cutoff) then
c Worksheets 3, 6 and 9.
         start=cutoff
         k=7
         if(mri.eq.3) add=add12(2,law)
         if(mri.eq.1) add=add12(4,law)
         if(mri.eq.2) add=add12(6,law)
      elseif(mri.eq.3.and.ti.gt.brk(5,3)) then
c Worksheet 2.
         start=brk(5,3)
         k=6
         add=add12(1,law)
      else
c Worksheets 1, 5 and 8.
         k=6
         if(mri.eq.3) k=5
         add=0d0
      endif

c Line 3 stops at start + $50,000. Within the window nyratio
c rounds line 7 or 9 to four decimal places only under option 88.
      flat=taxinc*(bps(k)/1d4)
      if(agi.ge.start+50000d0) then
         statax=flat
      else
         ratio=nyratio(agi-start,50000d0,scale)
         statax=statax+add+ratio*(flat-statax-add)
      endif
      return
      end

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

      double precision function ny215round(value,scale)
c Preserve a decimal half tie in a computed line. Only the terms
c entering that line can contribute to its floating-point error.
      implicit none
      double precision value,scale,half
      half=aint(abs(value))+.5d0
      ny215round=anint(value)
      if(abs(half-abs(value)).le.8d0*epsilon(1d0)*scale)
     &   ny215round=sign(anint(half),value)
      end

      double precision function ny215sum(a,n)
c Offsetting wages, profits or gains can cancel to a few cents.
c Sum in exact integer units when the inputs round-trip at a
c common decimal precision. Otherwise keep the original values.
      implicit none
      integer n,j
      double precision a(n),scale,units(n)
      ny215sum=sum(a)
      if(minval(a).ge.0d0.or.maxval(a).le.0d0) return
      scale=1d0
      do j=1,16
         if(sum(abs(a))*scale.gt.2d0**53) return
         units=anint(a*scale)
         if(all(units/scale.eq.a)) then
            ny215sum=sum(units)/scale
            return
         endif
         scale=10d0*scale
      enddo
      end

      double precision function ny215se(d,profit,step)
c 2012-2021 Schedule SE. Work in cents through
c each spouse's deduction.
      implicit none
      double precision d(255),profit(3,2),step(0:99),x(55)
      double precision ny215round,ssmax,base,pay(2),total,net
      double precision ny215sum,room,tax,trial,oasdi
      integer k
      common/xcom/x
      ny215se=0d0
      base=ssmax(int(d(101)))
      pay=d(85:86)
c A joint mtr=11 pass shares the step in proportion to wages.
c Form the totals independently so either can be close to zero.
c At zero original wages retain TAXSIM's equal split.
      if(step(11).ne.0d0.and.x(4).eq.2d0) then
         total=ny215sum(x(11:12),2)
         trial=ny215sum([x(11:12),step(11)],3)
         if(total.ne.0d0) pay=x(11:12)*(trial/total)
      endif
      do k=1,2
         trial=merge(step(17),0d0,k.eq.1)
         net=ny215sum([profit(:,k),trial],4)
         if(net.le.0d0) cycle
         net=ny215round(92.35d0*net,92.35d0*net)
         if(net.lt.40000d0) cycle
         room=100d0*max(0d0,base-max(0d0,pay(k)))
         if(int(d(101)).eq.2012) then
c Short Schedule SE lines 5-6. Wages that put the combined
c earnings above the base require long Schedule SE lines 10-13.
            if(room.lt.net.and.pay(k).gt.0d0) then
               oasdi=ny215round(.104d0*room,100d0*base)
               tax=anint(29d0*net/1000d0)
               ny215se=ny215se+anint(596d0*oasdi/1000d0)
     &                        +anint(tax/2d0)
               cycle
            endif
c Line 6 tests line 5 tax, including the cents rounding.
            tax=anint(133d0*net/1000d0)
            if(net.gt.100d0*base)
     &         tax=anint(29d0*net/1000d0)+1145040d0
            if(tax.le.1464330d0) then
               ny215se=ny215se+anint(5751d0*tax/10000d0)
            else
               ny215se=ny215se+anint(tax/2d0)+110000d0
            endif
            cycle
         endif
         tax=anint(29d0*net/1000d0)
         if(room.lt.net) then
            tax=tax+ny215round(.124d0*room,100d0*base)
         else
            tax=tax+anint(124d0*net/1000d0)
         endif
         ny215se=ny215se+anint(tax/2d0)
      enddo
      ny215se=ny215se/100d0
      end

      subroutine ny215(d,c,extnd,credit,fagi,law,tabagi,claim)
c IT-215-I (2021) pp. 2-3 and IT-201-I pp. 3, 14. Form each
c income line before rounding it to a whole dollar.
      implicit none
      double precision d(255),c(255),extnd(0:100),credit,fagi
      double precision x(55),fdiff,step(0:99),profit(3,2)
      double precision line(18),scale(18),ny215round,ny215se,ny215sum
      double precision seded,fedded,filing,eblf,other,gross,width
      double precision income,excess,ss,sscale,limit,rent
      double precision earned,eicf,start,earnmid,highmid
      double precision tabagi
      logical claim
      integer mtr,k,iyr,law
      common/xcom/x
      common/mtrstep/fdiff,mtr
      step=0d0
      step(mtr)=fdiff
      iyr=int(d(101))
      profit(:,1)=[x(53),d(211),d(212)]
      profit(:,2)=[x(54),d(214),d(215)]
c Option 87 has already replaced the federal SE tax. Option 79
c may pair this worksheet with a different federal year's rules.
      fedded=0d0
      if(iyr.ge.1990) fedded=.5d0*c(175)
      if(iyr.eq.2011.or.iyr.eq.2012) fedded=c(214)
      seded=fedded
      if(iyr.ge.2012.and.iyr.le.2021.and.extnd(87).le.0d0)
     &   seded=ny215se(d,profit,step)

c A combined wage trial changes line 1 by exactly fdiff,
c regardless of how payroll split the change.
      line=0d0
      line(1)=ny215sum([x(11:12),step(11),step(85),step(86)],5)
      line(2)=d(14)
c Take dividends before TAXSIM's synthetic .001 increment.
      line(3)=x(13)+step(12)
      line(4)=d(22)
      line(5)=d(21)+d(23)
      if(iyr.lt.1987) profit(2:3,:)=0d0
      line(6)=ny215sum([profit,step(17)],7)
c Keep the allowed Schedule D loss, Schedule E (including rental
c limits and option 86), UI and NY's recomputed Form 461 amount.
      line(7)=c(6)
      line(8)=d(19)
      line(10)=d(20)+d(72)
      line(11)=c(8)
      line(14)=c(78)
      if(law.eq.2020) line(14)=d(82)
      other=d(24)+d(224)
      line(16)=other+c(226)
      line(18)=(c(17)-fedded)+seded
      scale=abs(line)
      scale(5)=abs(d(21))+abs(d(23))
      if(c(5).eq.c(6)) scale(7)=abs(d(68))+abs(d(70))+abs(d(18))
      scale(10)=abs(d(20))+abs(d(72))
      if(extnd(86).le.0d0) scale(11)=abs(c(151))+sum(abs(d(74:79)))
     &                                +abs(d(213))
      scale(16)=abs(d(24))+abs(d(224))
      scale(18)=abs(c(17)-fedded)+abs(seded)

c IT-201 lines 1-18. For the state table, the subtraction lines
c cancel the refund and taxable Social Security. Round each other
c income line before adding. Only IT-215 needs the benefit below.
      tabagi=-ny215round(line(18),scale(18))
      do k=1,16
         if(k.ne.4.and.k.ne.15)
     &      tabagi=tabagi+ny215round(line(k),scale(k))
      enddo
c Household credit uses the federal total before NY subtractions.
      fagi=tabagi+ny215round(line(4),scale(4))+anint(c(79))
      if(.not.claim) return

c IRC 86. Compute taxable benefits from unrounded income, using
c the federal exclusion (including option 17). With a binding
c NY Form 461 limit, wages, UI and business income enter only as
c the allowed loss, plus any subsequent passive rental loss.
      income=sum(line(1:14))+other-line(18)
      sscale=sum(scale)
      if(c(226).gt.0d0) then
         limit=eblf(2021,d)
         rent=min(0d0,c(151))
         income=sum(line(2:5))+sum(line(7:10))+limit+rent
     &         +other-line(18)
         sscale=sum(scale(2:5))+sum(scale(7:10))+abs(limit)
     &         +abs(rent)+scale(16)+scale(18)
         scale(16)=scale(16)+scale(1)+scale(6)+scale(11)
     &            +scale(14)+abs(limit)
      endif
      gross=c(84)
      if(gross.gt.0d0) then
         excess=max(0d0,income+.5d0*gross-c(203))
         width=filing(int(d(2)),9000.,12000.,9000.,0.)
         sscale=sscale+gross+abs(c(203))
c Round directly to dollars. Rounding commutes with min, so a
c binding benefit cap never inherits tolerance from other income.
         if(excess.le.width) then
            ss=min(ny215round(.5d0*excess,sscale),
     &             ny215round(.5d0*gross,gross))
         else
            ss=.5d0*min(width,gross)+.85d0*(excess-width)
            ss=min(ny215round(ss,sscale+width),
     &             ny215round(.85d0*gross,gross))
         endif
         line(15)=ss
      endif
c IT-215 lines 6 and 8 exclude alimony. Line 8 rounds net profit
c after the SE deduction, independently of IT-201 lines 6 and 18.
      earned=ny215round(line(6)-seded,scale(6)+abs(seded))
      do k=1,18
         line(k)=ny215round(line(k),scale(k))
      enddo
      earned=line(1)+earned
      fagi=sum(line(1:16))-line(18)

c IT-215 line 1a. Recomputed income can qualify even when
c federal AGI ruled out the credit. Apply line 2 in nytax77
c for both the table and the continuous calculation.
      credit=0d0
      if(earned.lt.1d0.or.d(105).gt.0d0.or.d(197).lt.0d0.or.
     &   d(202).lt.0d0) return
      call eicage(2020,d,eicf)
c IT-215-I line 10 worksheet, pp. 3, 5-7. The lower of the two
c lookups phases in at the earnings midpoint and out at the
c higher midpoint. The first zero bands start at $15,950/$21,900.
      start=8880d0
      if(d(2).eq.2d0) start=14820d0
      earnmid=50d0*aint(earned/50d0)+25d0
      highmid=50d0*aint(max(earned,fagi)/50d0)+25d0
      excess=max(0d0,highmid-start)
      credit=eicf*anint(.0765d0*max(0d0,min(earnmid,7100d0-excess)))
      end

      subroutine nytax77(d,c,statax,law,propcr)
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2024,las=1)
      common/oneage/lone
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
      dimension tab88m(2,7), tab88s(2,7), tab88h(2,7)
      dimension tab89m(2,5), tab89s(2,5), tab89h(2,5)                           
      dimension tab95m(2,4), tab95s(2,4), tab95h(2,4)
      dimension tab96m(2,5), tab96s(2,5), tab96h(2,5)                           
      dimension tab97m(2,5), tab97s(2,5), tab97h(2,5)                           
      dimension tab03m(2,7), tab03s(2,7), tab03h(2,7)
      dimension tab04m(2,7), tab04s(2,7), tab04h(2,7)                           
      dimension tb04m(2,7), tb04s(2,7), tb04h(2,7)                              
      dimension tab06m(2,5), tab06s(2,5), tab06h(2,5)                           
      dimension tab09m(2,7), tab09s(2,7), tab09h(2,7)                           
      double precision dbasis(255),nyagi,nyti,nytable
      double precision agilim(2012:2017)
      logical tablemode
      double precision nyratio,brk(7,3),bps(8),eicdata(255)
      double precision eicrow(255)
      dimension tabv(2,7,3)
      data agilim/100000,102900,104600,106200,106950,107650/
      dimension tab21m(2,10), tab21s(2,10), tab21h(2,10),tab21(2,10)            
      dimension tab22(2,9,3),tab23(2,9,3)                                                                          
      dimension ed(2001:last),perc(2001:last)
      double precision max78(2,4),max79(2,3),max80(2,4),max81(2,5)
      double precision max85(2,6),max86(2,6)
      dimension stdr(1977:1984),stdmax(1977:1984)                               
      dimension stdm(1977:last),stds(1977:last),stdh(1977:last),                
     & stdd(1987:last)                                                          
      dimension xmp(1977:last)
      dimension htab1(2,5)
      logical nyboth,nytry
      common/nychoice/nyboth,nytry
      double precision hhcredny
      integer sep                                                               
      dimension ss(2018:2025)

      dimension chcrm(0:6)
      data chcrm/0,3000,6000,7500,8500,9000,9500/
      
c Itemized deduction limitation 
c beginning of new supplementary tax parameters for 2021+
c     bracket rates
      dimension strate1(2021:2021),strate2(2021:2021),
     & strate3(2021:2021),strate4(2021:2021),
     & strate5(2021:2021),strate6(2021:2021)
      logical in,childless21,oldt,olds
      logical filed215
      double precision modagi,agi215,ny215round,ny215sum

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
      data ss/    128400.d0, 135900.d0,142500.d0,148800.d0,155100.d0,           
     & 161700.d0, 168300.d0, 175200.d0/                                         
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
     &      23300.0d0,  8.0d0,     1.e20,  8.75d0/
      data tab87s/                                                              
     &       1000.0d0,  2.0d0,  3000.0d0,  3.0d0,  5000.0d0,  4.0d0,            
     &       7000.0d0,  5.0d0,  9000.0d0,  6.0d0, 11000.0d0,  7.0d0,            
     &      14000.0d0,  8.0d0,     1.e20,  8.75d0/
      data tab87h/                                                              
     &       1200.0d0,  2.0d0,  3400.0d0,  3.0d0,  5600.0d0,  4.0d0,
     &       7800.0d0,  5.0d0, 10000.0d0,  6.0d0, 12400.0d0,  7.0d0,
     &      15400.0d0,  8.0d0,     1.e20,  8.75d0/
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
     &     13000d0,4.55d0, 19000d0,5.55d0, 25000d0,6.55d0,
     &     1d20,7.59375d0/
      data tab95s/
     &      6500d0,4.55d0,  9500d0,5.55d0, 12500d0,6.55d0,
     &     1d20,7.59375d0/
      data tab95h/
     &      9000d0,4.55d0, 14000d0,5.55d0, 19000d0,6.55d0,
     &     1d20,7.59375d0/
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
     &     20000.0d0,   5.9d0, 100000.0d0, 6.85d0,500000.0d0,  7.50d0,
     &         1.e20,   7.7d0/
      data tab03m/                                                              
     &     16000.0d0,   4.0d0,  22000.0d0, 4.5d0 , 26000.0d0,  5.25d0,          
     &     40000.0d0,   5.9d0, 150000.0d0, 6.85d0,500000.0d0,  7.50d0,
     &         1.e20,   7.7d0/
      data tab03h/                                                              
     &     11000.0d0,   4.0d0,  15000.0d0, 4.5d0 , 17000.0d0,  5.25d0,          
     &     30000.0d0,   5.9d0, 125000.0d0, 6.85d0,500000.0d0,  7.50d0,
     &         1.e20,   7.7d0/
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
     &     40000.0d0,   5.9d0, 300000.0d0, 6.85d0,500000.0d0,  7.85d0,
     &         1.e20,   8.97d0/                                                 
      data tab09s/                                                              
     &      8000.0d0,   4.0d0,  11000.0d0, 4.5d0 , 13000.0d0,  5.25d0,          
     &     20000.0d0,   5.9d0, 200000.0d0, 6.85d0,500000.0d0,  7.85d0,
     &         1.e20,   8.97d0/                                                 
      data tab09h/                                                              
     &     11000.0d0,   4.0d0,  15000.0d0, 4.5d0 , 17000.0d0,  5.25d0,          
     &     30000.0d0,   5.9d0, 250000.0d0, 6.85d0,500000.0d0,  7.85d0,
     &         1.e20,   8.97d0/                                                 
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
c  not                                                                          
      data max78/
     &     21000.0d0,    .0d0 ,  23000.0d0, 1.0d0,  30000.0d0,  2.0d0,
     &         1.e20,   3.0d0/
      data max79/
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
c The federal disability income exclusion figure in to the NY pnsion            
c exclusion, but it's not worth calculating since we have no                    
c SOI variable post-84, when        
      rt = 0.                                                                   
      mst = int(d(2))                                                        
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      agi = c(2)
c Keep the dividend marker out of both taxes in IT-220 income.
      if(in(law,1977,1982)) agi=cleanfagi(d,c)
      if(law.eq.2020) agi=agi+d(82)-c(78)
      agi=agi+c(235)
c recomputed federal AGI for NYS EIC                                            
      agieic = agi                                                              

c New York State AGI ----------------
c NY Tax Law 612(c)(3-a), IT-201 line 29: age 59.5+, up to $20,000
c per qualifying spouse from pensions included in federal AGI.
c State and local government pensions were exempt before 1982 too,
c but the pension inputs do not separate them.
      pension=max(0d0,d(20)+d(72))
c Chapter 103 of the Laws of 1981 first applies in 1982.
      oldt=law.ge.1982.and.d(205).ge.59.5d0
      olds=law.ge.1982.and.mst.eq.2.and.d(206).ge.59.5d0
      pensub=0d0
c If only one age was given, the pension is that spouse's.
      if(oldt.and.olds.and.lone.eq.0) then
         pensub=min(pension,40000d0)
      elseif(oldt.or.olds) then
         pensub=min(pension,20000d0)
      endif
      agi=agi-d(22)-pensub
c Tax Law 612(b)(11) adds a tenth of a long-term gain, 1/5 of the
c 50% federal deduction or 1/6 of the 60% one that began in 1978
c (TSB-M-78(20)I, TSB-M-81(14)I). Option 79 can pair the years.
      if(in(law,1977,1981)) then
         if(d(101).lt.1978) then
            agi=agi+c(7)/5d0
         else
            agi=agi+c(7)/6d0
         endif
      endif
      if(law.ge.1984)agi=agi-c(79) 

c Standard Deduction ----------------                                           
c Sections 601 and 614 share the joint column.
      mj=mst
      if(law.ge.1987) mj=mstsurv(mst)
      if(law.le.1984) then
c TSB-M-78-(10)-I and TSB-M-81(3)-I give heads the joint
c minimum. Keep the single minimum for heads in 1977.
          if(mst.eq.1.or.(mst.eq.4.and.
     &       (law.eq.1977.or.int(d(3)).eq.2))) then
             stded=twn(stdr(law)*agi,stds(law),stdmax(law))              
          elseif(mst.ge.2.and.mst.le.6) then
             stded=twn(stdr(law)*agi,stdm(law),stdmax(law))                        
             stded=stded/sep                                                       
          endif                                                                   
      else if(law.ge.1985) then                                                 
c A separate return with a child (status 66) keeps this amount.
        if(mj.eq.1.or.sep.eq.2.or.(law.le.1986.and.mj.eq.4.and.
     &     int(d(3)).eq.2)) then
           stded=stds(law)                                                      
        else if(law.ge.1987.and.(mj.eq.4.or.mj.eq.7)) then
           stded=stdh(law)                                                      
        else                                                                    
           stded=stdm(law)                                                      
c          if(law.ge.2001.and.sep.eq.2) stded=6500.                             
        endif                                                                   
      endif                                                                     
c Standard deductions for dependents                                            
      if(law.ge.1987.and.d(105).gt.0.0d0) stded = stdd(law)                  
c Itemized Deductions                                                           
      xitded = 0.                                                               
      if(c(26).gt.0.and.law.le.2017) then
c IT-201 subtracts only income tax included on Schedule A.
c Through 2009 the subtraction excludes elected sales tax.
         sttax=d(50)
         if(law.ge.2004.and.law.le.2009.and.d(101).lt.2018
     &      .and.c(215).gt.c(217)) sttax=0d0
c Option 79: a federal return from 2018 can deduct sales tax
c instead. c(217) is the total before the federal limit.
         if(law.le.2009.and.d(101).ge.2018d0) then
c From 2004 the sales election can already be in d(50).
            if(law.ge.2004.and.c(208).gt.0d0) sttax=0d0
            sales=c(217)-sttax-d(51)-d(54)
            if(sales.gt..005d0) sttax=0d0
         endif
         if(law.le.1990) then
            xitded=max(0d0,c(24)-sttax)
         else
            base=c(30)-sttax
            if(law.ge.2010) call nysalt(d,c,base,sttax)
c Federal itemized deductions worksheet, line 3. Medical costs,
c investment interest, casualty and gambling losses are protected.
            if(c(34).gt.0d0.and.(law.le.2009.or.law.ge.2013)) then
               subject=c(30)-c(20)-c(236)-d(53)-d(168)
               floor=.1*max(0d0,c(2))
               casu=max(0d0,d(61)-100d0-floor)
               if(d(101).eq.2009)
     &            casu=max(0d0,d(61)-max(500d0,floor))
               subject=subject-casu
c In 1991-96 the subtraction adjustment limitation worksheet
c applies the federal reduction to other subject expenses first.
               if(law.le.1996) then
                  adj=max(0d0,c(34)-.8d0*(subject-sttax))
               else
c Worksheet 2 allocates the federal reduction to the taxes in
c proportion to their share of line 3.
                  share=0d0
                  if(subject.gt.0d0) share=c(34)/subject
c Line 3 carries four decimal places from 1999 and specifies
c rounding to the fourth place from 2003.
                  if(int(extnd(88)).eq.1) then
                     if(law.ge.1999.and.law.le.2002)
     &                  share=aint(10000d0*share)/10000d0
                     if(law.ge.2003)
     &                  share=anint(10000d0*share)/10000d0
                  endif
                  adj=sttax*share
               endif
               base=c(24)-sttax+min(sttax,adj)
            else if(c(30).gt.0d0.and.c(24).ne.c(30)) then
c A separate cap on federal deductions can apply without Pease.
               base=base*c(24)/c(30)
            endif
            xitded=max(0d0,base)
         endif
      endif
      if(law.ge.1988) then
        call nyitem(d,c,law,agi,agieic,0d0,xitded)
      endif
      deduc=max(stded,xitded)
c Federal itemizers can use either method (1985 IT-201, line 45).
c For heads and surviving spouses of 1978-86 with tax preference
c items, itick 0 has the tax with the standard deduction, 2 with
c smaller itemized ones. If those don't save, 3 goes back.
      itick=0
901   continue
                                                   
c Exemptions for Dependents ONLY                                                
      if(law.le.1987) then                                                      
         exemp=c(68)*xmp(law)                                              
      else                                                                      
         exemp=d(8)*xmp(law)                                                 
c IT-201 item H: dependents whom the filer can claim federally.
         if(d(105).gt.0d0.and.int(d(101)).ge.2005) exemp=0d0
      endif                                                                     
c Taxable Income                                                                
c IT-220 years already use cleanfagi. Remove the marker once
c for both the schedule and the worksheet limits.
      off=agimill(int(d(101)))/stflate(d)
      if(in(law,1977,1982)) off=0d0
      taxinc=max(0d0,agi-off-deduc-exemp)
      taxy = taxinc                                                             
c 1985-86 IT-201 lines 49-52. Separate federal returns require
c separate NY forms (status 4), with no family adjustment.
c Only a joint return pays the line 52 tax on the adjustment.
      famded = 0.                                                               
      if(mst.eq.2.and.in(law,1985,1986)) then
c IT-201 line 49, Tables A and B. At each $1,000 boundary
c the joint return still gets the higher adjustment.
        if(int(extnd(88)).eq.1) then
          famcap=3000d0
          if(law.eq.1986) famcap=4000d0
          excess=max(0d0,anint(100d0*agi)/100d0-31000d0)
          steps=ceiling(min(8d0,excess/1000d0))
          famded=max(0d0,min(.5d0*taxy,famcap)-500d0*steps)
        else if(law.eq.1985) then
          lowfam(2,7)=1.e20                                                     
          lowfam(2,8)=1.e20                                                     
          if(taxy.le.6000) then                                                 
            famded=max(0.0d0,(.5*taxy)-tablki(lowfam,9,agi,d))               
          else if(taxy.gt.6000.and.taxy.le.36000.) then                         
            famded=tablki(hifam1,7,agi,d)                                    
          endif                                                                 
        else if(law.eq.1986) then                                               
c 1986 IT-201 instructions, p. 15: half less $3,000 or $3,500 here.
          lowfam(2,7)=3000d0
          lowfam(2,8)=3500d0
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
      if(mj.eq.1.or.mj.eq.3.or.mj.eq.6)mri=1
      if(mj.eq.4.or.mj.eq.7)mri=2
      if(mj.eq.2.or.mj.eq.5)mri=3
      tablemode=in(law,1987,2021).and.int(extnd(88)).eq.1
      if(tablemode.or.in(law,2012,2020)) then
c Exclude the synthetic dividend from the worksheet amounts so
c exact thresholds stay in the lower tier.
         call nyagibasis(d,c,law,agi,agieic,divoff,fagi,
     &                   nyagi,fscale)
c Split income can leave a few bits above an exact threshold.
         scale=fscale+abs(agieic-agi)
         tol=64d0*epsilon(1d0)*scale
         nyti=max(0d0,nyagi-deduc-exemp)
         if(abs(nyagi-anint(nyagi)).le.tol) nyagi=anint(nyagi)
         if(in(law,1991,2011)) then
            nyti=wcent(nyti,d)
         elseif(abs(nyti-anint(nyti)).le.tol) then
            nyti=anint(nyti)
         endif
      endif
c Compare income with limits in whole cents, without the $.001
c TAXSIM adds to dividends. Straight lines use cagi, not rounded.
      cagi=agi-off
      agix=wcent(cagi,d)
      tix=wcent(taxinc,d)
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
c From 2003 to 2005 the 7.7% bracket starts above $500,000.
      ntop=7
      if(tix.le.500000d0) ntop=6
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
     &  call look(tab95s,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)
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
     &  call look(tab03s,taxinc,ntop,n,statax,1.0d00,0.0d0,rt,d)
       if(mri.eq.2)                                                             
     &  call look(tab03h,taxinc,ntop,n,statax,1.0d00,0.0d0,rt,d)
       if(mri.eq.3)                                                             
     &  call look(tab03m,taxinc,ntop,n,statax,1.0d00,0.0d0,rt,d)
      else if(law.ge.2004.and.law.le.2005) then                                 
       if(mri.eq.1)                                                             
     &  call look(tab04s,taxinc,ntop,n,statax,1.0d00,0.0d0,rt,d)
       if(mri.eq.2)                                                             
     &  call look(tab04h,taxinc,ntop,n,statax,1.0d00,0.0d0,rt,d)
       if(mri.eq.3)                                                             
     &  call look(tab04m,taxinc,ntop,n,statax,1.0d00,0.0d0,rt,d)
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
      else if(in(law,2012,2020)) then
         call nytax12(law,mri,nyagi,nyti,taxinc,scale,statax,rt)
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
c v41 for 2003-11. Each bracket includes its upper limit, so read
c the rate half a cent under taxable income in whole cents. The tax
c above stays on unrounded income. Columns follow mri.
      if(in(law,2003,2011)) then
         ntabv=7
         tabv=reshape([tab09s,tab09h,tab09m],[2,7,3])
         if(law.eq.2003) tabv=reshape([tab03s,tab03h,tab03m],[2,7,3])
         if(in(law,2004,2005))
     &      tabv=reshape([tab04s,tab04h,tab04m],[2,7,3])
         if(in(law,2006,2008)) then
            ntabv=5
            tabv(:,1:5,:)=reshape([tab06s,tab06h,tab06m],[2,5,3])
         endif
         call look(tabv(1,1,mri),max(0d0,tix-.005d0),ntabv,n,vtax,
     &             1d0,0d0,rt,d)
      endif
c The worksheets for 1991-2002 and 2006-08 tax all taxable income
c at the year's top rate, even if the filer's own rate rt is lower.
      toprt=tab97s(2,5)/100d0
      if(law.le.1994) toprt=tab89s(2,5)/100d0
      if(law.eq.1995) toprt=tab95s(2,4)/100d0
      if(law.eq.1996) toprt=tab96s(2,5)/100d0
      if(law.ge.1991.and.law.le.2005) then
        if(agix.gt.100000.and.agix.le.150000) then
         excess=min(50000d0,cagi-100000d0)
c IT-201 Worksheet 1, line 7. Round the fraction to four places.
         if(tablemode)
     &      excess=50000d0*nyratio(nyagi-100000d0,50000d0,scale)
         if(tablemode.and.law.le.2003) then
c Line 4. Use the table before recapture.
            if(nyti.lt.65000d0) then
               mtbl=1
               if(mri.eq.2) mtbl=3
               if(mri.eq.3) mtbl=2
               statax=nytable(law,mtbl,nyti)
            else if(law.eq.2003.and.mri.eq.1.and.nyti.ge.1d5) then
c The printed base at $100,000, $6,453, is already exact.
            else
c Above the table, round only the schedule base at $65,000.
c Accumulate in basis points to preserve half-dollar ties.
               call nybrackets(law,brk,bps)
               base=0d0
               lower=0
               do i=1,7
                  base=base+(brk(i,mri)-lower)*bps(i)
                  lower=int(brk(i,mri))
                  if(lower.eq.65000) exit
               enddo
               statax=statax+(anint(base/1d4)-base/1d4)
            endif
         endif
         if(law.le.2002) then
          statax = statax +(taxinc * toprt - statax) *excess/50000d0
         else
          if((mri.eq.1.and.tix.le.100000).or.
     &       (mri.eq.2.and.tix.le.125000).or.
     &       mri.eq.3)
     &statax = statax +(taxinc *.0685 - statax) *excess/50000d0
          if(mri.eq.1.and.tix.gt.100000)
     &     statax = statax +397. *excess/50000d0
          if(mri.eq.2.and.tix.gt.125000)
     &     statax = statax +563. *excess/50000d0
          endif
        else if(agix.gt.150000) then
         if(law.le.2002) then                                                   
          statax = taxinc *toprt
         else                                                                   
          if(agix.le.500000) then
c Worksheet 4, line 3. The rate falls each year.
           rate4=.075d0
           if(law.eq.2004) rate4=.07375d0
           if(law.eq.2005) rate4=.0725d0
           excess=min(50000d0,cagi-150000d0)
           if(tablemode)
     &      excess=50000d0*nyratio(nyagi-150000d0,50000d0,scale)
c                                                                               
           if((mri.eq.1.and.tix.le.100000).or.
     &        (mri.eq.2.and.tix.le.125000).or.
     &        (mri.eq.3.and.tix.le.150000)) statax = taxinc * .0685
c                                                                               
           if(mri.eq.1.and.tix.gt.100000)
     &     statax = 397.+ statax +(taxinc * rate4 - statax-397.)
     &   *excess/50000.
          if(mri.eq.2.and.tix.gt.125000)
     &     statax = 563.+ statax +(taxinc * rate4 - statax-563.)
     &   *excess/50000.
          if(mri.eq.3.and.tix.gt.150000)
     &     statax = 794.+ statax +(taxinc * rate4 - statax-794.)
     &   *excess/50000.
c                                                                               
         else                                                                   
           statax = taxinc * .077                                               
         endif                                                                  
        endif                                                                   
       endif                                                                    
      endif
      if(law.ge.2006.and.law.le.2008) then                                      
          if(agix.gt.100000.and.agix.le.150000) then
            excess = taxinc * toprt - statax
            ratio = min(50000d0,cagi-100000d0)/50000
            if(tablemode)
     &         ratio=nyratio(nyagi-100000d0,50000d0,scale)
            statax = statax + ratio * excess                                    
         else if(agix.gt.150000) then
            statax = taxinc * toprt
         endif                                                                  
      endif                                                                     
      if(law.ge.2009.and.law.le.2011) then                                      
        if(agix.gt.100000.and.agix.le.150000) then
c tax computation worksheet 1                                                   
           excess = taxinc * .0685d0 - statax
           ratio = min(50000d0,cagi-100000d0)/50000
           if(int(extnd(88)).ne.0) ratio=anint(ratio*1d4+1d-7)/1d4
           statax = statax + ratio * excess
        else if(agix.gt.150000.and.agix.le.500000) then
c Worksheet 3, lines 8-10 are zero for AGI up to $300,000.
            ratio = twn(cagi-300000d0,0d0,50000d0)/50000
            if(int(extnd(88)).ne.0) ratio=anint(ratio*1d4+1d-7)/1d4
            if(mri.eq.3) then                                                   
               if(tix.le.300000) then
c tax computation worksheet 2                                                   
                 statax = taxinc * .0685                                        
               else                                                             
c tax computation worksheet 3                                                   
                 excess = taxinc * .0785d0 - statax - 794
                 statax = statax + ratio * excess + 794                         
               endif                                                            
            else if (mri.eq.1) then                                             
               if(tix.le.200000) then
                 statax = taxinc * .0685                                        
               else                                                             
                 excess = taxinc * .0785d0 - statax - 397
                 statax = statax + ratio * excess + 397                         
               endif                                                            
            else if (mri.eq.2) then                                             
               if(tix.le.250000) then
                 statax = taxinc * .0685                                        
               else                                                             
                 excess = taxinc * .0785d0 - statax - 563
                 statax = statax + ratio * excess + 563                         
               endif                                                            
            endif                                                               
        else if(agix.gt.500000.and.agix.le.550000) then
c Worksheets 4 and 5 use the same AGI fraction for all filers.
            ratio = min(50000d0,cagi-500000d0)/50000
            if(int(extnd(88)).ne.0) ratio=anint(ratio*1d4+1d-7)/1d4
            if(mri.eq.3) then
               cutoff = 300000
               base4 = 794
               base5 = 3794
            else if(mri.eq.1) then
               cutoff = 200000
               base4 = 397
               base5 = 2397
            else
               cutoff = 250000
               base4 = 563
               base5 = 3063
            endif
            taxmax = taxinc * .0897d0
            if(tix.le.cutoff) then
c Worksheet 4 floors line 7 at zero and limits line 12 to line 3.
               excess = max(0d0,taxmax - statax - base4)
               statax = min(taxmax,statax + ratio * excess + base4)
            else
c tax computation worksheet 5
               excess = taxmax - statax - base5
               statax = statax + ratio * excess + base5
            endif
        else if(agix.gt.550000) then
c tax computation worksheet 6                                                   
            statax = taxinc * .0897
        endif                                                                   
      endif                                                                     
      if(law.eq.2021) then 
         call nytax21(d,agi,taxinc,mri,statax,tab21)
      elseif(law.eq.2022) then 
         call nytax22x(agi,taxinc,mri,statax)
      elseif(law.ge.2023) then
         call nytax23(agi,taxinc,mri,statax,tab23)
      endif
      childless21=.false.
      if(law.ge.2020) call stateeicdata(d,law,eicrow)
      if(law.eq.2021.and.sep.eq.1) childless21=eicrow(225).eq.0d0
      filed215=childless21.and.extnd(88).eq.1d0
      if(tablemode.and.law.ge.2012) then
         if(law.lt.2020) eicrow=d
         call ny215(eicrow,c,extnd,eitc,agi215,law,tabagi,filed215)
      endif
c New York State Tax Table. Preserve the schedule rate in rt and
c the high-AGI worksheets. IT-201 requires whole dollars from 2012,
c so line 33 meets the AGI limit in whole dollars.
      if(tablemode) then
         agicap=100000d0
         limit=65000
         if(law.le.1988) limit=50000
         if(law.ge.2012) then
            agicap=agilim(min(law,2017))
c Keep IT-201 line 33 for IT-216 even with another federal year.
            careagi=tabagi-anint(pensub)
            if(int(d(101)).eq.law) then
               tabagi=careagi
            else
c With another federal year, round the total once.
               tabagi=anint(nyagi)
            endif
            nyti=tabagi-anint(deduc)-anint(exemp)
         else
            tabagi=agix
         endif
         if(nyti.lt.limit.and.
     &      (law.le.1990.or.tabagi.le.agicap)) then
c Single and separate share column 1. Use the joint column for
c qualifying surviving spouses even if converted to heads.
            mtbl=1
            if(mst.eq.4.or.mst.eq.7) mtbl=3
            if(mst.eq.2.or.mst.eq.5.or.int(x(4)).eq.5) mtbl=2
            statax=nytable(law,mtbl,nyti)
         endif
      endif
c IT-201 line 52 tax on the joint family adjustment
      famtax = 0.                                                               
      if(famded.gt.0)                                                           
     & call look(famtab,famded,4,n,famtax,1.0d00,0.0d0,frt,d)                
      statax = statax + famtax    
c New York items of tax preference, 1977-86: other than capital
c gains (otherp), and the federal gain deduction (gainp), less a
c fifth before 1982 (Tax Law 622(b)(4), TSB-M-78(20)I and 81(14)I).
      otherp=0d0
      gainp=0d0
      if(in(law,1977,1986)) then
         gainp=c(7)
         if(law.le.1981) gainp=.8d0*c(7)
         otherp=d(81)+d(83)+d(88)+d(89)+d(116)
c The dividend exclusion counts from 1983 (IT-220 line 1).
         if(law.ge.1983)
     &      otherp=otherp+max(0d0,d(12)-eicdiv()-c(4))
c Adjusted itemized deductions counted through 1982. A reported
c total d(81) already has them. From 1980 restore disallowed
c income tax to AGI before the 60% limit (Tax Law 622(b)(5),
c TSB-M-80(11)I), keeping both bases nonnegative.
         if(law.le.1982.and.d(81).le.0d0) then
          if(in(int(d(101)),1976,1982)) then
            restored=0d0
            if(law.ge.1980) then
               sttax=max(0d0,d(50))
               restored=.6d0*min(sttax,max(0d0,c(168)+sttax))
c Through 1978 the federal amount still includes income tax.
               if(d(101).lt.1979) restored=sttax
            endif
            otherp=otherp+max(0d0,c(35)-restored)
          else
            otherp=otherp+adjitemny(law,d,c,sttax)
          endif
         endif
      endif
c Maximum Tax on personal service income  ONLY for 1978-1986                    
      save = 0.                                                                 
      if(law.ge.1978.and.law.le.1986) then                                      
c TSB-M-80(6)I and 81(18)I. Count only income in NY AGI.
        dbasis=d
        dbasis(20)=pension-pensub
        dbasis(72)=0d0
        psinc=max(dbasis(94),dbasis(11)+dbasis(17)+dbasis(20)
     &     +dbasis(72)+.3d0*(dbasis(75)+dbasis(79)-dbasis(80)),0d0)
        psinc=max(0d0,psinc-dbasis(26)-c(12)-c(14))
c IT-250 line 2 takes off the deduction for working couples.
        if(law.ge.1982.and.d(101).le.1986) psinc=max(0d0,psinc-c(32))
c                                                                               
        percen = 0.                                                             
        if(agi.gt.0) percen = min(1.d0,psinc/agi)                               
c IT-250 lines 6 and 8 use IT-201 line 50 after the 1985-86
c family adjustment. The separate tax on line 52 is unchanged.
        pstinc=percen*(taxy-famded)
c Capital gains were an item here through 1980 (Tax Law
c 603-A(c)(2), TSB-M-78(14)I and 81(12)I).
        prefny=otherp
        if(law.le.1980) prefny=otherp+gainp
        pstinc=max(0d0,pstinc-prefny)
c     subtract the 'extra' tax on personal income over a certain level          
        if(law.eq.1978) then
          call look(max78,pstinc,4,n,save,1.0d00,0.0d0,psrt,d)
        else if(law.eq.1979) then
          call look(max79,pstinc,3,n,save,1.0d00,0.0d0,psrt,d)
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
c IT-201 line 40 uses the same line 19a as IT-215, including
c when the earned income credit itself has phased out.
c IT-215, IT-216 and IT-213 use IT-201 line 19a in 2020.
      fedagi=c(2)
      if(law.eq.2020.and.int(d(101)).eq.2020) fedagi=agieic
      if(int(d(105)).ne.1) then
c Defer 1978-86 until IT-220 below. Federal AGI replaced New
c York household gross income in 1987 (TSB-M-87(9)I).
         if(law.ge.1987) then
            hhagi=agieic
            if(tablemode.and.law.ge.2012) hhagi=agi215
            if(x(4).eq.6.or.x(4).eq.66) then
               hcred=hhsepny(law,hhagi,2+int(d(8)),hhca)
            else
               ih=int(d(7)+d(8))
               hcred=hhcredny(d,c,law,hhagi,mst,sep,ih,hhca)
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
c IT-216 line 12. Each band includes its top.
         top96=bandtop(agi,cagi,13999d0,.01d0,d)
         chcr = c(176)*tablki(chld96,12,top96,d)
      else if(law.eq.1997) then                                                 
         if(agix.le.10000d0) then
            percen = .6                                                           
         else if(agix.lt.14000d0) then
            percen = .595 - .0001*(agi - 10100.)                                  
         else                                                                    
            percen = .2                                                           
         endif                                                                   
         chcr = c(176)*percen                                               
      elseif(law.eq.1998) then                                                 
         if(agix.le.17000d0) then
            percen = 1.                                                           
         else if(agix.lt.30000d0) then
            percen = .997 - .0000615*(agi - 17100.)                               
         else                                                                    
            percen = .2                                                           
         endif                                                                   
         chcr = c(176)*percen                                               
      elseif(law.eq.1999) then                                                  
         if(agix.le.35000d0) then
            percen = 1.                                                           
         else if(agix.lt.50000d0) then
            percen = .997 - .00005*(agi - 35100.)                                 
         else                                                                    
            percen = .2                                                           
         endif                                                                   
         chcr = c(176)*percen                                               
      elseif(in(law,2000,2005)) then                                                  
c IT-216 line 13 on New York AGI: 1.10 up to $25,000, down to 1.00
c at $40,000, 1.00 to $50,000, down to .20 at $65,000. The printed
c table has the share at the middle of each $200 band. Line 11 is
c the federal credit before the limit to tax. With option 79 a
c federal year through 1986 has that in c(53), later years in c(176).
         rinc=agi
         if(int(extnd(88)).eq.1)
     &      rinc=24900d0+200d0*ceiling((agix-25000d0)/200d0)
         percen=1.1d0-.1d0*twn((rinc-25000d0)/15000d0,0d0,1d0)
     &         -.8d0*twn((rinc-50000d0)/15000d0,0d0,1d0)
         if(int(extnd(88)).eq.1) percen=anint(1000d0*percen)/1000d0
         care = c(176)
         if(int(d(101)).le.1986) care = c(53)
         chcr = care*percen
      elseif(law.ge.2006) then
c IT-216 line 9 takes whole-dollar IT-201 federal income from
c 2012. Keep the earlier cents rule and the default slope.
         fcagi=fedagi
         if(tablemode.and.law.ge.2012) then
            fcagi=agi215
         elseif(extnd(88).gt.0d0) then
            fcagi=wcent(fedagi,d)
         endif
         if(law.ge.2018) then 
c IT-216 line 10 table (on federal AGI, line 9): .35 to $15,000,
c less .01 for each $2,000 or part over $15,000, not below .20
            phaseout=.01*ceil((fcagi-15000)/2000)
            chr=max(.20d0,min(.35d0,.35d0-phaseout))
         elseif(law.le.2017) then
c IT-216 line 10 (2006-2017): decimal from the Table for line 10 on
c federal AGI (line 9): .35 up to $15,000, .01 less for each $2,000
c over $15,000, not less than .20.
            phaseout=max(0d0,fcagi-15d3)/2d3
            chr=max(.20d0,.35d0-.01d0*ceil(phaseout))
         endif
         if(law.le.2017) then 
            ndep=min(2,numlt(13,d))
         elseif(law.ge.2018) then 
c IT-216 line 5: 9,000 if five or more qualifying persons
            ndep=min(5,numlt(13,d))
         endif        
         chcrmax=chcrm(ndep)
c IT-216 lines 6-8 apply the earnings test with New York's cap.
         chcrmin=c(254)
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
c IT-216 line 13 uses IT-201 income, rounded by line on the form.
            if(tablemode) then
               frac=care216(careagi)
            else
               frac=pnycdc(cagi,agix)
            endif
         endif
         chcr=min(chcrmax,chcrmin)*frac*chr
         if(sep.eq.2) chcr=0
c IT-216 follows eligibility for the federal credit.
         if(d(105).gt.0d0.and.int(d(101)).ge.2005) chcr=0
      endif           
      if(law.eq.1977.or.law.ge.1996) then                                       
         statax = statax - chcr                                                 
      else                                                                      
         statax = max(0.0d0,statax - chcr)                                      
      endif
c Real Property Tax Credit - refundable. A household taking the
c 1979 property tax deduction cannot also claim IT-214.
      hy=max(0d0,c(2)+d(91)-c(79)+d(41))
      pcred=propcr
      if(law.eq.1979.and.reald.gt.0d0) pcred=0d0
c 2021 IT-214. Claimable dependents remain ineligible.
      if(law.eq.2021.and.d(105).gt.0) pcred=0d0

      amt=0d0
      if(in(law,1977,1986)) then
c IT-220 lines 1-2.
         hhpref=gainp+otherp
c Lines 22-28. IT-201 line 53 less care and property credits.
c The household credit on line 54 does not reduce this offset.
         hhtax=max(0d0,taxbc-chcr-pcred)
         xtinc=max(0d0,hhpref-5000d0/sep-hhtax)
c At the section 606(b) cutoff use the regular tax as reported
c on IT-201 for both the IT-220 offset and the credit cap.
c Keep smooth tax and rates when cents do not change eligibility.
         if(in(law,1979,1981).and.gainp.gt.0d0.and.
     &      int(d(105)).ne.1) then
            regtax=wcent(taxbc,d)
            offset=max(0d0,regtax-chcr-pcred)
            prefinc=max(0d0,hhpref-5000d0/sep-offset)
            if(wcent(agi+prefinc,d).lt.25000d0.neqv.
     &         wcent(agi+xtinc,d).lt.25000d0) then
               xtinc=prefinc
               statax=max(0d0,regtax-chcr)
            endif
         endif
         amt=.06d0*xtinc
c The household credit's test adds minimum taxable income to NY
c income. In 1986 separate filers combine both spouses' exemptions.
         if(law.ge.1978.and.int(d(105)).ne.1) then
            hhagi=agi+xtinc
            ih=int(c(68))
            if(law.le.1985) then
c Section 606(b) tests the combined income at exclusive limits.
               if(law.ge.1983) hhagi=cleanfagi(d,c)+(agi-c(2))
     &            +xtinc
c Test whole cents. The smoothed table keeps the exact income.
               if(int(extnd(88)).gt.0) hhagi=wcent(hhagi,d)
               if(wcent(hhagi,d).lt.25000d0)
     &            hcred=(tablki(htab1,5,hhagi,d)
     &            +xif(law.ge.1982,5.0d0))/sep
            elseif(x(4).eq.6.or.x(4).eq.66) then
               hcred=hhsepny(law,hhagi,1+ih,hhca)
            else
               hcred=hhcredny(d,c,law,hhagi,mst,sep,ih,hhca)
            endif
            hcred=min(hcred,statax)
            statax=statax-hcred
         endif
      endif
      if(itick.lt.3.and.in(law,1978,1986).and.
     &   (mst.eq.4.or.mst.eq.5).and.int(d(3)).ne.2.and.
     &   xitded.gt.0d0.and.xitded.lt.stded.and.
     &   gainp+otherp.gt.0d0) then
c In 1979-81 let tcalc2 settle each election separately. The
c lower state tax can cost the federal Schedule A deduction.
         if(in(law,1979,1981).and.int(extnd(30)).eq.0) then
            nyboth=.true.
            if(nytry) then
               deduc=xitded
               itick=3
               goto 901
            endif
         else
            itick=itick+1
            if(itick.eq.1) then
               stdtax=statax-pcred+amt
               deduc=xitded
               itick=2
               goto 901
            elseif(statax-pcred+amt.ge.stdtax) then
               deduc=stded
               goto 901
            endif
            itick=3
         endif
      endif

c New York State earned income credit - refundable                              
      earncr = 0.                                                               
      if(law.ge.1994.and.law.le.1995)                                           
     & earncr = earate(law)*c(59)                                          
      if(law.ge.1996.and.law.le.2019)                                           
     & earncr = max(0.0d0,earate(law)*c(59)-min(hcred,taxbc))
      if(law.ge.2020) then                                                      
c Federal EIC earnings, IRC 32(c)(2), exclude nonprop. Federal
c years before 1987 (option 79) don't set c(255).
        earny = c(255)
        if(d(101).lt.1987d0) earny = c(37)
        if(.not.filed215) then
c In 2021 use only IT-215 line 2 below. The federal test would
c count active S corporation income.
          nkids=int(eicrow(225))
          if(tablemode.and.law.eq.2020.and.d(101).eq.2020d0
     &       .and.extnd(79).eq.0d0.and.c(226).eq.0d0
     &       .and.fedagi.eq.c(2)) then
c IT-215 copies the federal credit when line 19a is unchanged.
            eitc=c(59)
          else if(tablemode) then
c Use Worksheet B earnings and whole-dollar AGI. In 2020
c IT-201 line 19a includes UI, gift and Form 461 adjustments.
            off=agimill(int(d(101)))
            base=fagibase(d,c,1d0)
            benefit=c(79)+(base-(c(2)-off))
            call formlines(d,c,base,benefit,off,1d0,adj,ein,
     &                     .true.,.true.)
            if(law.eq.2020.and.d(101).eq.2020d0) then
               adj=adj+anint(rndup(d(82)))-anint(rndup(c(78)))
     &            +anint(rndup(c(235)))
               if(c(226).gt.0d0) adj=agi215
            endif
            eicdata=c
c eiccalc removes the dividend marker from its AGI input, and what
c the marker does to taxable benefits. Whole dollars hold neither.
            eicdata(2)=adj+off
            eicdata(79)=0d0
            call eiccalc(eicrow,eicdata,law,ein,eitc,rtbs,nkids,
     &                   nkids,.false.,.false.,1d0,.true.)
            if(law.eq.2020.and.eiclimit(d,c).gt.3650d0) eitc=0d0
          else if(law.eq.2020) then
c Line 19a may differ from federal AGI, which eiccount reads.
c Give eiccount's worker a private copy of the credit inputs.
            eicdata=c
            eicdata(2)=fedagi
            call eiccalc(eicrow,eicdata,law,earny,eitc,rtbs,nkids,
     &                   nkids,.false.,.true.,1d0,.true.)
          else
            call eiccount(eicrow,law,earny,eitc,rtbs,nkids,nkids,
     &                    .false.,law.ne.2021,.true.)
          endif
c IT-215 line 1, Tax Law 606(d) and 607(a). Both years require
c a filer aged 25-64 only when there is no qualifying child.
c As in law87, eiccount returns the credit before the age test.
          call eicage(2020,eicrow,eicf)
          eitc=eitc*eicf
        endif
c 2021 IT-215-I uses the pre-ARP indexed amounts without an
c EIC child (Rev. Proc. 2020-45, sec. 3.07).
        if(childless21.and..not.filed215.and.eitc.gt.0d0) then
          modagi=eicmagi(d,law)
          eicstart=8880d0
          if(mst.eq.2) eicstart=14820d0
c The continuous calculation uses federal MAGI and the published
c $543 maximum. The phase-in at $7,100 would otherwise pay $543.15.
          excess=max(0d0,max(earny,modagi)-eicstart)
          eitc=max(0d0,min(.0765d0*earny,543d0-.0765d0*excess))
c IT-215-I starts at $1. Allow for cancellation only in this
c test, leaving earny and the credit continuous. Count only the
c terms in federal earnings.
          if(earny.lt.1d0) then
c Each trial wage includes its own share of the marginal step.
            eicscale=abs(x(11))+abs(x(12))
     &        +abs(d(85)-x(11))+abs(d(86)-x(12))
            eicscale=eicscale+abs(x(53))+abs(x(54))
     &        +abs(d(17)-(x(53)+x(54)))
c Option 79 can shift the state year. Unlike law79, law87 and
c law24 include business and professional income and deduct
c the federal SE adjustment (computed separately in 2011-12).
            if(d(101).ge.1987) then
              eicscale=eicscale+abs(d(211))+abs(d(212))
     &          +abs(d(214))+abs(d(215))
              if(in(int(d(101)),2011,2012)) then
                eicscale=eicscale+abs(c(214))
              else
                eicscale=eicscale+.5d0*abs(c(175))
              endif
            endif
            if(1d0-earny.gt.64d0*epsilon(1d0)*eicscale) eitc=0d0
          endif
        endif
c IT-215-I (2021) line 2 and IRC 32(i).
c eicdiv removes the CSV marker unless PUF omitted it.
        if(law.eq.2021) then
          dbasis=d
c Like IN, exclude active scorp gains and losses from Schedule E.
c Passive amounts enter through otherprop. Option 89 also copied
c two active business inputs there. Option 86 replaces the total.
          if(extnd(86).gt.0d0) then
            passive=c(8)
          else
            if(extnd(89).gt.0d0)
     &         dbasis(79)=dbasis(79)-x(3)-x(23)
            passive=ny215sum([dbasis(74:79),c(151)],7)
          endif
c Sum offsetting gains at their input precision. Keep the
c federal amount for a capped loss or earlier option 79 law.
          gain=c(6)
          if(c(5).eq.c(6).and.d(101).ge.1997d0)
     &       gain=ny215sum(dbasis([68,70,18]),3)
          disqy=dbasis(12)-eicdiv()+dbasis(14)+max(0d0,gain)
     &         +max(0d0,passive)
          if(tablemode) disqy=eiclimit(dbasis,c)
          if(disqy-3650d0.gt.64d0*spacing(3650d0)) eitc=0d0
        endif
        earncr = max(0.0d0,earate(law)*eitc-min(hcred,max(0d0,taxbc)))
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
c IT-213: the child is claimed as a dependent on the federal return.
      if(d(105).gt.0d0.and.int(d(101)).ge.2005) numctc=0
      eschcr = 0.d0
      cphase = 110000.d0/sep                                                    
      if(mst.eq.1.or.mst.eq.4.or.mst.eq.7) cphase = 75000.d0                    
c With dependents, d(2) can be head of household on a separate return.
      if(d(3).eq.2) cphase = 55000d0
      
      if(in(law,2006,2017)) then
c        IT-213 lines 6-8: federal CTC plus additional CTC.
         flin8 = c(81)+c(93)
c With option 79 a 2021 federal credit is all refundable, and both
c slots hold the whole of it.
         if(int(d(101)).eq.2021) flin8 = c(93)
c From 2018 the federal amount also holds $500 for each dependent
c who isn't a qualifying child. Line 6 is the child tax credit, so
c keep no more than the children's own part after the phaseout,
c worked out as on the federal return.
         kyr = int(d(101))
         if(kyr.ge.1997) then
            call phasebase(d,kyr,fbase,ftol,phss)
            if(int(extnd(88)).eq.1) fbase=wcent(fbase,d)
         endif
         if(in(kyr,2018,2026).and.kyr.ne.2021) then
            odc = 500d0*max(0d0,d(8)-nfed)
            if(odc.gt.0d0) then
               child = chmax(kyr)
               if(int(extnd(7)).eq.1.and.kyr.le.2023) child = 800d0
               child = child*nfed
               top = 200000d0
               if(int(d(2)).eq.2) top = 400000d0
               over = 1000d0*phaseunits(fbase,top,1000d0,ftol)
               cut = min(.05d0*over,child+odc)
               child = child*(1d0-cut/(child+odc))
               flin8 = min(flin8,child)
            endif
         endif
         alin2 = anint(c(2))
c        Cap the combined credit at the separate-return limit.
c        Match law87's phaseout, including option 88 rounding.
c        The limit is tested in whole cents.
         if(d(3).eq.2) then
            steps = max(0d0,ceil((c(2)-cphase-.01d0)/1000d0))
            if(int(extnd(88)).eq.1.and.kyr.ge.1997)
     &         steps = phaseunits(fbase,cphase,1000d0,ftol)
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
         alin2 = fedagi
c        Worksheet A lines 4-6: round the whole-dollar excess up
c        to a multiple of $1,000 before applying the 5% reduction.
         alin2 = anint(alin2)
         if(tablemode) alin2=agi215
         alin4 = 1000d0*ceiling(max(0d0,alin2-cphase)/1000d0)
         alin5 = .05d0*alin4
         alin6 = max(0d0,alin1-alin5)
         if(alin6.gt.0.d0) then
c           Part 2 of Worksheet A
            alin7 = c(52)+c(70)
            care = c(53)
c The 2021 federal care credit is refundable, so none is on
c Schedule 3 line 2, the only care credit on line 8.
            if(int(d(101)).eq.2021) care = 0d0
            eld = c(54)
c Line 8 works the federal care and elderly credits out again at
c IT-201 line 19a. TAXSIM has no inputs for its other credits.
c c(176) is the care credit before the limit to tax, at rate
c c(73). Schedule R lines 14-20 cut the elderly credit by 7.5% of
c income over $7,500, or $10,000 joint. c(55) is that excess as
c filed. Leave out dependent filers, who can't claim a child.
            if(law.eq.2020.and.int(d(101)).eq.2020.and.
     &         d(105).le.0d0.and.c(73).gt.0d0.and.
     &         abs(fedagi-c(2)).gt..005d0) then
               if(int(extnd(88)).eq.1) then
                  base = cleanfagi(d,c)+(fedagi-c(2))
                  tol = childtol(d,c,law,.false.,0d0)
                  pct = cdccrate(2020,base,tol)
               else
                  pct = max(0d0,(fedagi-15000d0)/2000d0)
                  pct = .01d0*max(20d0,35d0-pct)
               endif
               care = min(c(176)*pct/c(73),max(0d0,alin7-d(34)))
               if(c(54).gt.0d0) then
                  excess = max(0d0,fedagi-7500d0)
                  if(mst.eq.2) excess = max(0d0,fedagi-10000d0)
                  eld = max(0d0,c(54)-.075d0*(excess-c(55)))
               endif
            endif
            alin8 = d(34)+care+eld
            alin9 = max(0d0,alin7-alin8)
            flin6 = min(alin6,alin9)
c IT-213 Worksheet C caps the larger alternative at unused credit.
            clin3 = alin6-flin6
            call ny213c(d,c,nfed,clin4a,clin7)
            clin6 = .15d0*max(0d0,clin4a-3000d0)
            flin7 = min(clin3,max(clin6,clin7))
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
      ctc=eschcr
      statax = statax - earncr - edcred - eschcr - pcred                        
c Family Tax Relief Credit-refundable-with a dependent under 17 y.o.            
      famref = 0.                                                               
      if((law.ge.2015..and.law.le.2016).and.statax.ge.0.d0.and.                 
     &(agix.ge.40000d0.and.agix.le.300000d0).and.ndeplt(17,d).gt.0
     &.and.(d(105).le.0d0.or.int(d(101)).lt.2005)) then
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
c IT-220 repealed from 2014 (Laws of 2014, Ch. 59, Part J).
c For 1977-86 use the IT-220 computed with the household credit.
      if(law.le.2013.and..not.in(law,1977,1986)) then
         ded=5000.d0/sep
c IT-220 line 18 cannot be negative after refundable credits.
         taxpaid=statax
         if(law.ge.2006) taxpaid=max(0d0,taxpaid)
         xtinc=max(0d0,d(81)+d(83)+d(88)+d(89)+d(116)-ded-taxpaid)
         amt=.06d0*xtinc
      endif
      statax=statax+amt
c NY Tax Law 606(d)(8). A timely resident's supplement is 25%
c of IT-215 line 16 after the household credit. Use the allowed
c credit in cents so a subcent tax offset cannot break a tie.
c Test the $25 minimum before rounding the payment itself.
      rebate=0d0
      if(law.eq.2021.and.extnd(30).le.0d0) then
         eiccents=ny215round(100d0*earncr,100d0*earncr)
         rebat1=0d0
         if(eiccents.ge.10000d0) rebat1=anint(.25d0*eiccents)/100d0
         call nychildpay(d,c,law,ctc,rebat2)
         rebate=rebatef(rebat1+rebat2,law,2021,2022)
      endif
      statax=statax-rebate
c the rebate is in v40, as in nytax for 2022 and later
      credit=credit+rebate
      return                                                                    
      end                                                                       
c Tax Law 606(c-1)(4) and (5). Test $25 before rounding the
c payment. Keep the original 2021 income comparison.
      subroutine nychildpay(d,c,law,ctc,pay)
      implicit double precision(a-h,o-z)
      double precision ny215round
      common /psubr/ dummy(13),extnd(0:100)
      dimension d(255),c(255)
      if(int(extnd(88)).eq.1) then
c Use the same rounded IT-201 income lines as IT-213.
         call ny215(d,c,extnd,unused,rbagi,law,tabagi,.false.)
      elseif(law.eq.2021) then
         rbagi=cleanfagi(d,c)+childtol(d,c,law,.false.,0d0)
      else
         rbagi=wcent(cleanfagi(d,c),d)
      endif
      pct=1d0
      if(rbagi.ge.10000d0) pct=.75d0
      if(rbagi.ge.25000d0) pct=.50d0
      if(rbagi.ge.50000d0) pct=.25d0
      ctccents=ny215round(100d0*ctc,100d0*ctc)
      pay=0d0
      if(pct*ctccents.ge.2500d0) pay=anint(pct*ctccents)/100d0
      end

      subroutine nytax21(d,income,taxinc,mri,statax,tab)
      implicit double precision(a-h,o-z)
      double precision income,tab(2,10),base(10,3)
      dimension d(255)
      integer mri
      data base/
     & 0,340,484,600,1042,4579,13109,72166,450683,2510683,
     & 0,512,730,901,1568,6072,16304,108584,435097,2495097,
     & 0,686,976,1202,2093,9170,19403,144905,419414,2479414/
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

      agi=income
c Match the rate column for survivors mapped to household head.
      mst=d(2)
      if(mst.eq.4.and.mri.eq.3) mst=2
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
c IT-201-I pp. 52-57. Test the limits in whole cents. That drops
c TAXSIM's $.001 dividend, unless self-employment tax leaves the
c income just under a half cent. rin includes both ends. At a shared
c taxable income limit the first matching worksheet wins.
      agx=anint(100d0*rndup(agi))/100d0
      tix=anint(100d0*rndup(taxinc))/100d0
      if(int(extnd(88)).eq.1) then
c IT-201-I p. 51. Line 4 starts at the printed dollar amount.
         lower=0
         do i=1,10
            if(tix.le.tab(1,i)) exit
            lower=int(tab(1,i))
         enddo
         statax=base(i,mri)+(taxinc-lower)*tab(2,i)/100d0
      endif
      wkst1=j.and.agx.gt.107650.and.agx.le.25d6.and.tix.le.161550
      wkst2=j.and.rin(agx,16155d1,25d6).and.rin(tix,16155d1,3232d2)
      wkst3=j.and.rin(agx,3232d2,25d6).and.rin(tix,3232d2,215535d1)
      wkst4=j.and.rin(agx,2155350d0,25d6).and.rin(tix,215535d1,5d6)
      wkst5=j.and.rin(agx,5d6,25d6).and.tix.gt.5d6
      wkst6=j.and.agx.gt.25d6
     
      wkst7=s.and.agx.gt.107650.and.agx.le.25d6.and.tix.le.215400
      wkst8=s.and.rin(agx,2154d2,25d6).and.rin(tix,2154d2,107755d1)
      wkst9=s.and.rin(agx,1077550d0,25d6).and.rin(tix,107755d1,5d6)
      wkst10=s.and.rin(agx,5d6,25d6).and.tix.gt.5d6
      wkst11=s.and.agx.gt.25d6
      wkst12=h.and.agx.gt.107650.and.agx.le.25d6.and.tix.le.269300
      wkst13=h.and.rin(agx,2693d2,25d6).and.rin(tix,2693d2,161645d1)
      wkst14=h.and.rin(agx,161645d1,25d6).and.rin(tix,161645d1,5d6)
      wkst15=h.and.rin(agx,5d6,25d6).and.tix.gt.5d6
      wkst16=h.and.agx.gt.25d6
 
c Line 4 plus line 6 of worksheets 6, 11 and 16 stands for the tax
c at the full rate of the worksheet below, but can be cents short
c of it. Use rlow, that rate, as a floor so that tax never falls.
c Their excess leaves out TAXSIM's $.001 dividend, so that the
c marginal rate at exactly $25,000,000 is right.
      offset=.001d0
      if(int(extnd(88)).eq.1) then
c Each phase-in starts at a multiple of $5 and spans $50,000.
c After selecting the worksheet, round to $5 for a four-place
c share. Use the same cents as the worksheet tests above.
         agi=5d0*anint(agx/5d0)
         offset=0d0
      endif
      a6=-9
      rlow=0d0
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
              excess=.103d0*taxinc-statax-63086d0
              ratio=(agi-5d6)/50000d0
              statax=statax+ratio*excess+63086d0
          endif                                                            
      elseif(wkst6) then
          if(agi.ge.25050000) then                                           
              statax = .109d0*taxinc                                 
          else                                                             
              if(tix.le.161550) then
                  a6=474
                  rlow=.0597d0
              elseif(tix.le.323200) then
                  a6=1056
                  rlow=.0633d0
              elseif(tix.le.2155350) then
                  a6=2736
                  rlow=.0685d0
              elseif(tix.le.5d6) then
                  a6=63086
                  rlow=.0965d0
              else
                  a6=95586
                  rlow=.103d0
              endif
              a6=max(a6,rlow*taxinc-statax)
              save=.109d0*taxinc-statax-a6
              excess=max(0d0,agi-25d6-offset)
              ratio=excess/50000
              statax=ratio*save+statax+a6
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
              statax=.0685d0*taxinc
          else 
              save=.0685d0*taxinc-statax-526
              excess=agi-215400d0
              ratio=excess/50000d0
              statax=statax+ratio*save+526
          endif
      elseif(wkst9) then 
          if(agi.ge.1127550d0) then  
              statax=.0965d0*taxinc
          else
              save=.0965d0*taxinc-statax-1646
              excess=agi-1077550
              ratio=excess/50000
              statax=statax+ratio*save+1646
          endif
      elseif(wkst10) then 
          if(agi.ge.5050000) then 
              statax=.103d0*taxinc
          else
              save=.103d0*taxinc-statax-31817
              excess=agi-5d6
              ratio=excess/50000
              statax=statax+ratio*save+31817
          endif
      elseif(wkst11) then 
          if(agi.ge.25050000) then
              statax=.109d0*taxinc
          else
              if(tix.le.215400) then
                  a6=526
                  rlow=.0633d0
              elseif(tix.le.1077550) then
                  a6=1646
                  rlow=.0685d0
              elseif(tix.le.5d6) then
                  a6=31817
                  rlow=.0965d0
              else
                  a6=64317
                  rlow=.103d0
              endif
              a6=max(a6,rlow*taxinc-statax)
              save=.109d0*taxinc-statax-a6
              excess=max(0d0,agi-25d6-offset)
              ratio=excess/50000
              statax=statax+ratio*save+a6
          endif
      elseif(wkst12) then 
          if(agi.ge.157650) then 
              statax=.0633d0*taxinc
          else
              save=.0633d0*taxinc-statax
              excess=agi-107650
              ratio=excess/50000
              statax=statax+ratio*save
          endif              
      elseif(wkst13) then 
          if(agi.ge.319300) then 
              statax=.0685d0*taxinc
          else
              save=.0685d0*taxinc-statax-742
              excess=agi-269300
              ratio=excess/50000
              statax=statax+ratio*save+742
          endif
      elseif(wkst14) then 
          if(agi.ge.1666450) then 
              statax=.0965d0*taxinc
          else
              save=.0965d0*taxinc-statax-2143
              excess=agi-1616450
              ratio=excess/50000
              statax=statax+ratio*save+2143
           endif
      elseif(wkst15) then
           if(agi.ge.5050000) then
              statax=.103d0*taxinc
           else
              save=.103d0*taxinc-statax-47403
              excess=agi-5d6
              ratio=excess/50000
              statax=statax+ratio*save+47403
           endif
      elseif(wkst16) then 
           if(agi.ge.25050000) then 
               statax=.109d0*taxinc
           else
               if(tix.le.269300) then
                   a6=742
                   rlow=.0633d0
               elseif(tix.le.1616450) then
                   a6=2143
                   rlow=.0685d0
               elseif(tix.le.5d6) then
                   a6=47403
                   rlow=.0965d0
               else
                   a6=79903
                   rlow=.103d0
               endif
               a6=max(a6,rlow*taxinc-statax)
               save=.109d0*taxinc-statax-a6
               excess=max(0d0,agi-25d6-offset)
               ratio=excess/50000
               statax=statax+ratio*save+a6
           endif
      endif
      if(int(extnd(30)).eq.1331) write(*,ny21)
      return
      end

c Adjusted itemized deductions above 60% of income, for New York
c 1977-82 law when option 79 pairs it with a federal year that has
c no such preference, before 1976 or after 1982. The New York year
c decides which deductions count. d and c are the federal year's,
c and sttax is the state income tax New York takes off c(24).
      double precision function adjitemny(law,d,c,sttax)
      implicit double precision(a-h,o-z)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      dimension d(255),c(255)
      adjitemny=0d0
      if(c(26).le.0d0) return
      lawfed=int(d(101))
c Medical and casualty deductions never count.
      fagi=cleanfagi(d,c)
      casu=d(61)
      if(lawfed.ge.1964) casu=casu-100d0
      if(lawfed.ge.1983) casu=casu-.1d0*max(0d0,fagi)
c In 2009 Schedule A takes the larger reduction only.
      if(lawfed.eq.2009) casu=d(61)-
     &   max(500d0,.1d0*max(0d0,fagi))
      out=c(20)+max(0d0,casu)
      if(law.le.1978) then
c Form 4625: total deductions up to AGI. Taxes count.
         fagi=max(0d0,fagi)
         adjitemny=max(0d0,min(fagi,c(24)-out)-.6d0*fagi)
         return
      endif
c Form 6251 line 4a takes taxes off deductions and AGI. In the CSV
c otheritem goes with them, as in law79. From 1980 New York leaves
c its income tax in AGI (TSB-M-80(11)I). c(215) has the income or
c sales tax from 1987, and all taxes up to the limit from 2018.
      if(.not.ispuf) out=out+d(66)
      taxes=d(51)+d(54)
      if(lawfed.lt.1987) then
         taxes=taxes+sttax+d(52)+d(55)
      elseif(lawfed.lt.2018) then
         taxes=taxes+c(215)
      else
         taxes=c(215)
      endif
      base=fagi-out-taxes
      if(law.ge.1980) base=base+min(taxes,sttax)
      adjitemny=max(0d0,c(24)-out-taxes-.6d0*max(0d0,base))
      end
