
      subroutine nctax(d,c,statax,law)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
      if(law.le.2021) then 
         call nctax77(d,c,statax,law)
      else 
         call nctax22(d,c,statax,law)
      endif
      return
      end

      subroutine nctax77(d,c,statax,law)
c 2024 rt14 from str 8nov2023 page9
c other values unchanged                                  
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      logical isexe,agevars,depvars,ispuf
      common/fedctc/ctcred
      common/mtrstep/fdiff,mtr
      logical gone,none
      logical, save :: ended=.false.,formno=.false.
      save /fedctc/
      common/comexe/isexe,agevars,depvars,ispuf
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255)                                           
      common /psubr/ xndxf,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension tab77(2,5), tabs89(2,2), tabh89(2,2), tabm89(2,2)               
      dimension tabs91(2,3), tabh91(2,3), tabm91(2,3)                           
      dimension tabs01(2,4), tabh01(2,4), tabm01(2,4)                           
      dimension tabs07(2,4), tabh07(2,4), tabm07(2,4)                           
      dimension tabs08(2,3), tabh08(2,3), tabm08(2,3)                           
      dimension xemp(1990:1994),xexemp(1995:2013,2),child(1981:2013)            
      dimension xmp(1977:1993),xmp2(1977:1993),xmpc(1977:1993),                 
     & stdm(1989:last),stds(1989:last),stdh(1989:last)                          
      dimension ctc95(1995:2017),eicr(2008:2013),
     &chd18(2,6,3),chd22(2,7,3)                                       
      logical overcent,overlim,in
      logical, save :: itemize(3)=.false.
      logical, save :: tied(3)=.false.
      integer trial,election
      logical useitem,won
      double precision itemdue
      double precision hcred,wcred,lcred                                        
      common/xcom/x(55)
      common/oneage/lone
      dimension caretab(2,3),ch95(4),chlow(4),chhigh(4),rt14(2014:last)
      integer ch,sep,ifile(7)
      data ifile/1,2,1,3,1,1,3/                                                            
c eic rate for 2008-2013                                                        
      data eicr/.035d0,4*.05d0,.045d0/                                          
c standard deduction chart in D-401 instructions or 1989+ from tax form                                                  
      data stdm/14*5000.d0,5500.d0,10*6000.d0,2*15000.d0,16500.d0,              
     & 2*17500.d0,20000.d0,2*21500.d0,3*25500.d0,las*25500d0/                                          
      data stds/25*3000.d0,2*7500.d0,8250.d0,2*8750.d0,10000.d0,                
     & 2*10750.d0,3*12750.d0,las*12750d0/                                                              
      data stdh/25*4400.d0,2*12000.d0,13200.d0,2*14000.d0,15000.d0,
     & 2*16125.d0,3*19125d0,las*19125d0/
c 2018 new Child deduction                                                      
      data chd18/
     s   20000.d0,2500.d0, 30000.d0,2000.d0,40000.d0,1500.d0,          
     s   50000.d0,1000.d0, 60000.d0, 500.d0,   1.e20,0.d0,   
     m   40000.d0,2500.d0, 60000.d0,2000.d0,80000.d0,1500.d0,          
     m  100000.d0,1000.d0,120000.d0, 500.d0,   1.e20,0.d0,             
     h   30000.d0,2500.d0, 45000.d0,2000.d0,60000.d0,1500.d0,          
     h   75000.d0,1000.d0, 90000.d0, 500.d0,   1.e20,0.d0/             

      data chd22/
     s   20000.d0,3000.d0, 30000.d0,2500.d0,40000.d0,2000.d0,          
     s   50000.d0,1500.d0, 60000.d0,1000.d0,70000.d0, 500.d0,   
     s   1.e20,      0.d0,             
     m   40000.d0,3000.d0, 60000.d0,2500.d0, 80000.d0,2000.d0,          
     m  100000.d0,1500.d0,120000.d0,1000.d0,140000.d0, 500.d0,   
     m   1.e20,      0.d0,             
     h   30000.d0,3000.d0, 45000.d0,2500.d0, 60000.d0,2000.d0,          
     h   75000.d0,1500.d0, 90000.d0,1000.d0,105000.d0, 500.d0,   
     h   1.e20,      0.d0/ 
c "income tax rate of" in D-401 instructions           
      data rt14 /.058d0,2*.0575d0,2*.05499d0,3*.0525d0,.0499d0,
     3 .0475d0,.045d0,.0425/         
      data ctc95 /   8*60.0d0,    75.0d0, 14* 100.0d0/                          
c S.L. 1981-899 (outside care), 1985-656 sec. 10, 2006-18 sec. 9.
c Double the one-person limit for two or more qualifying children.
      data child /4*2000d0,21*2400d0,8*3000d0/
      data ch95/  60000.0d0,  100000.0d0,  80000.0d0,  50000.0d0/               
c new in 2014                                                                   
      data chlow /20000.0d0,  40000.0d0, 32000.0d0,  20000.0d0/                 
      data chhigh/50000.0d0, 100000.0d0, 80000.0d0,  50000.0d0/                 
c                                                                               
      data tab77 /2000.0d0,       3.0d0,   4000.0d0,      4.0d0,                
     &      6000.0d0,       5.0d0,  10000.0d0,      6.0d0,                      
     &         1.e20,       7.0d0 /                                             
      data tabs89/12750.0d0, 6.0d0, 1.e20, 7.0d0/                               
      data tabh89/17000.0d0, 6.0d0, 1.e20, 7.0d0/                               
      data tabm89/21250.0d0, 6.0d0, 1.e20, 7.0d0/
      data tabs91/12750.0d0, 6.0d0, 60000.0d0,  7.0d0,  1.e20, 7.75d0/          
      data tabh91/17000.0d0, 6.0d0, 80000.0d0,  7.0d0,  1.e20, 7.75d0/          
      data tabm91/21250.0d0, 6.0d0,100000.0d0,  7.0d0,  1.e20, 7.75d0/          
      data tabs01/12750.0d0, 6.0d0 , 60000.0d0,  7.0d0,                         
     & 120000.0d0, 7.75d0,   1.e20, 8.25d0/                                     
      data tabh01/                                                              
     &     17000.0d0, 6.0d0 , 80000.0d0,  7.0d0, 160000.0d0, 7.75d0,            
     &         1.e20, 8.25d0/                                                   
      data tabm01/                                                              
     &     21250.0d0, 6.0d0 ,100000.0d0,  7.0d0, 200000.0d0, 7.75d0,            
     &         1.e20, 8.25d0/                                                   
      data tabs07/                                                              
     &     12750.0d0, 6.0d0 , 60000.0d0,  7.0d0, 120000.0d0, 7.75d0,            
     &         1.e20, 8.0d0/                                                    
      data tabh07/                                                              
     &     17000.0d0, 6.0d0 , 80000.0d0,  7.0d0, 160000.0d0, 7.75d0,            
     &         1.e20, 8.0d0/                                                    
      data tabm07/                                                              
     &     21250.0d0, 6.0d0 ,100000.0d0,  7.0d0, 200000.0d0, 7.75d0,            
     &         1.e20, 8.0d0/                                                    
      data tabs08/                                                              
     &     12750.0d0, 6.0d0 , 60000.0d0,  7.0d0,      1.e20, 7.75d0/            
      data tabh08/                                                              
     &     17000.0d0, 6.0d0 , 80000.0d0,  7.0d0,      1.e20, 7.75d0/            
      data tabm08/                                                              
     &     21250.0d0, 6.0d0 ,100000.0d0,  7.0d0,      1.e20, 7.75d0/            
      data xmp / 3*2000.0d0, 9*2100.0d0, 5*0.0d0 /                              
      data xmp2/ 3*1000.0d0, 9*1100.0d0, 5*0.0d0 /                              
      data xmpc/ 3*600.0d0,700.0d0,8*800.0d0, 5*0.0d0/                          
      data xemp/ 50.0d0, 150.0d0, 300.0d0, 350.0d0,  450.0d0/                   
      data xexemp/                                                              
     &    250.0d0,    50.0d0,   150.0d0,   200.0d0,   250.0d0, 300.0d0,         
     &    400.0d0,   500.0d0,   550.0d0,   600.0d0,   700.0d0, 800.0d0,         
     &    900.0d0,  1000.0d0,2*1150.0d0,  1200.0d0,2*2500.0d0,                  
     &    500.0d0,   550.0d0,   650.0d0,   700.0d0,  750.0d0, 800.0d0,          
     &    900.0d0,  1000.0d0,  1050.0d0,  1100.0d0, 1200.0d0,
     &   1300.0d0,  1400.0d0,
     &   1500.0d0,2*1650.0d0,  1700.0d0,2*2000.0d0/                             
      rt = 0.                                                                   
      mst = int(d(2))                                                        
c G.S. 105-134.2 and D-401 use the joint column for survivors.
      if(law.ge.1989.and.mst.eq.4.and.mstsurv(mst).eq.5) mst=2
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
c D-400 line 6 and the Schedule S Social Security subtraction.
      fedagi=c(2)
      exss=c(2)-c(79)
      tol=0d0
      if(law.ge.2016) then
         call kyncagi(d,c,fedagi,exss,scale,ui,.false.)
         tol=64d0*epsilon(1d0)*(scale+abs(fedagi-exss))
      endif
c Through 2015 subtract benefits and the direct marker once.
      if(law.le.2015) then
         bump=agimill(int(d(101)))/stflate(d)
         fedagi=fedagi-bump
c Option 79. Before 1989 neither earner deducts SE tax. The code
c of 1 January 1989 that S.L. 1989-728 takes over has it.
c Restore the federal deduction before splitting the residual.
c Slots 17 and 216 already carry each business at gross income.
         if(law.lt.1989) fedagi=fedagi+fedsed(d,c)
         exss=fedagi-c(79)
      endif
      agi=fedagi
      if(law.le.1988)agi=agi+d(62)+c(235)
c Social Security Benefits are not taxable in NC                                
      agi=agi-c(79)
c An earlier federal year can still exclude income taxable in
c 1987-88. Restore it before working out the credit's income tests.
      if(law.le.1986.or.
     &   (law.le.1988.and.sep.eq.1.and.d(101).le.1986d0)) then
c Federal 1981 pooled interest and dividends, even under option 79.
c Remove the marker from both gross and taxable dividends.
        grossmill=0d0
        if(.not.ispuf.and.d(12).ne.0d0)
     &     grossmill=.001d0/stflate(d)
        restored=divexc(d,c,int(d(101)))-grossmill+bump
        agi=agi+max(0.0d0,c(5)-c(6))+
     &   max(0.0d0,restored)+(d(82)-c(78))
      endif                                                                     
c Separate incomes have no federal two-earner deduction.
      if(law.le.1988) agi=agi+c(32)
      if(law.ge.1989) then                                                      
        agi=agi-d(22)                                                        
c        agi=max(0.0d0,agi-min(d(20)+d(72),0.0d0,d(9)*2000.))          
      endif                                                                     
c need to check this see page 8 1991 form??????                                 
c Inna's answer is that calculations of North Car. taxable income               
c have nothing to do with agi (06/22/98)                                        
      if(law.ge.1991) agi=agi-d(56)
      ch = 0                                                                    
      if(d(8).gt.0.and.d(8).lt.2) ch = 1                                  
      if(d(8).gt.1) ch = 2                                                   
c      STATE TAXES BEFORE 1989                                                  
c      must divide up income, deductions, etc                                   
c      before 1989, no joint filing allowed                                     
c      itemized deductions somewhat different from federal deductions           
      if(law.le.1988) then                                                      
c G.S. 105-141(b)(28): $200 per person in 1980-81.
c 1982 keeps $100, as its law wasn't read.
        filers=1d0
        if(mst.eq.2) filers=2d0
        savint=0d0
        if(law.eq.1982) savint=min(100d0,d(14)/filers)
        if(law.eq.1980.or.law.eq.1981)
     &     savint=min(200d0,d(14)/filers)
c G.S. 105-147(11),(15) use income after the exclusion.
        ag=max(0d0,agi)
        if(law.le.1981) ag=max(0d0,agi-filers*savint)
c no carryover contributions allowed                                            
        gifts=d(58)+d(59)
        char=min(gifts,.15d0*ag)
        proper=d(51)+d(53)+d(56)                                       
        health=d(47)+d(48)+d(49)                                       
        casu = d(61)                                                         
        if(law.ge.1983) casu = max(0.0d0,d(61)-.1*ag)                        
c Former G.S. 105-147(5) allows all interest on taxable assets.
        xitded=char+proper+d(57)+casu+
     &          d(62)+d(63)+max(health-.05*ag,0.0d0)                      
       if(law.le.1978) then                                                     
        xitded=xitded+min(d(64),4800.0d0)                                    
       else if(law.eq.1979.or.law.eq.1980) then                                 
        xitded=xitded+min(d(64),ch*2000.d0)                                  
       endif                                                                    
       if(mst.eq.2) then                                                        
c G.S. 105-147(22). Keep earnings with their owner. The total
c in slot 17 includes the spouse's share in 216.
         own=d(85)+d(17)-d(216)+d(211)+d(212)
         spouse=d(86)+d(216)+d(214)+d(215)
c Exclude both interest shares before a loss limits income.
         both=agi
         if(law.eq.1980.or.law.eq.1981) then
            both=agi-filers*savint
            agi=ag
         endif
c Split the rest in half. Each spouse is taxed alone, so one's
c business loss doesn't lower the other's income.
         yh=min(both-min(0d0,own,spouse),
     &      max(own,spouse)+(both-own-spouse)/2d0)
         yw=max(0d0,both-yh)
c  interest exclusion                                                           
          if(law.eq.1982) then
            yh=max(0.0d0,yh-savint)
            yw=max(0.0d0,yw-savint)
          endif                                                                 
c  have to figure deductions and exemptions separately                          
          if(d(9).gt.1) then                                                 
            oh=1.                                                               
            ow=1.                                                               
          else if(d(9).gt.0..and.d(9).lt.2.) then                         
            oh=1.                                                               
            ow=0.                                                               
          else                                                                  
            oh=0.                                                               
            ow=0.                                                               
          endif                                                                 
          if(d(10).gt.1.) then                                               
            bh=1.                                                               
            bw=1.                                                               
          else if(d(10).gt.0..and.d(10).lt.2.) then                       
            bh=1.                                                               
            bw=0.                                                               
          else                                                                  
            bh=0.                                                               
            bw=0.                                                               
          endif                                                                 
c S.L. 1979-801, secs. 48-55, 65. The higher earner claims
c all children. On equal earnings use the primary filer first.
          if(law.ge.1980) then
            if(d(9).eq.1d0.and.
     &         merge(d(206),d(205),own.ge.spouse).ge.65d0) then
              oh=0d0
              ow=1d0
            endif
            eh=(2d0+oh+bh)*xmp2(law)+d(8)*xmpc(law)
            ew=(1d0+ow+bw)*xmp2(law)
          else
            ch=nint(d(8)*.5)
            cw=d(8)-ch
            eh=xmp2(law)+(oh+bh)*xmp(law)+ch*xmpc(law)
            ew=xmp(law)+(ow+bw)*xmp(law)+cw*xmpc(law)
          endif
c Nobody enters who paid the expenses. Give the spouse with less
c income half, but no more than the income that the exemption
c leaves, and the other spouse the rest.
          xw=min(.5d0*xitded,max(0d0,yw-ew))
          xh=xitded-xw
          if(law.le.1979) then                                                  
            sth=min(.1*yh,500.0d0)                                              
            stw=min(.1*yw,500.0d0)                                              
          else if(law.ge.1980.and.law.le.1988) then                             
            sth=min(.1*yh,550.0d0)                                              
            stw=min(.1*yw,550.0d0)                                              
          endif                                                                 
       else                                                                     
          if(law.ge.1980.and.law.le.1982)
     &       agi=max(0.0d0,agi-savint)
          if(law.le.1979) then                                                  
            stded=min(.1*max(0.0d0,agi),500.0d0)                                
          else                                                                  
            stded=min(.1*max(0.0d0,agi),550.0d0)                                
          endif                                                                 
          deduc=max(stded,xitded)                                               
c A separate return cannot identify the higher earner.
          personal=xmp(law)
          if(law.ge.1980.and.sep.eq.1) then
            personal=xmp2(law)
            if(mst.eq.4.or.mst.eq.7) personal=2d0*xmp2(law)
          endif
          exemp=personal+(d(9)+d(10))*xmp2(law)+d(8)*xmpc(law)
          delta=filing(mst,20000.,40000.,15000.,20000.)
          taxinc=max(0.0d0,agi-deduc-exemp)                                     
          call look(tab77,taxinc,5,n,statax,1.0d00,0.0d0,rt,d)               
       endif                                                                    
      endif                                                                     
c STATE TAXES AFTER 1989                                                        
c Standard Deduction                                                            
c tax (not agi) calculation changes dramatically in 1989                        
      if(law.ge.1989) then                                                      
        if(mst.eq.1) then                                                       
          stded=stds(law)                                                       
        else if(mst.eq.4.or.mst.eq.7) then                                      
          stded=stdh(law)                                                       
        else                                                                    
          stded=stdm(law)/sep                                                   
        endif                                                                   
c Additions for standard deductions for age 65 or older or blind                
        xndx = 0.                                                               
        if(law.le.2013)                                                         
     &     xndx = (d(9)+d(10))*sorm(mst,750.0d0,600.0d0)                  
        stded = stded+xndx                                                      
c Standard deduction for dependents through 2013                                
        if ((law.ge.1994.and.law.le.2013).and.d(105).gt.0.) then             
         eary = c(37)                                                      
         if (law.ge.1998.and.law.le.2011) eary = eary + 250                     
         if (law.ge.2012) eary = eary + 300                                     
         if(mst.eq.1)  then                                                     
            stded = min(stded,max(500.0d0,eary))                                
         else if(mst.eq.4.or.mst.eq.7) then                                     
            stded = min(stded,max(500.0d0,eary))                                
         else                                                                   
            stded = min(stded,max(500.0d0,eary))                                
         endif                                                                  
        endif                                                                   
c Itemized Deductions                                                           
c Both branches use the limited c(24).
        if(law.le.2011) then                                                    
          if(c(26).gt.0.) then                                             
           deduc = min(d(50),max(c(24) - stded,0.0d0))                  
           xitded = deduc                                                       
          else                                                                  
           deduc = max(c(3) - stded,0.0d0)                                 
          endif                                                                 
        else if(law.ge.2012.and.law.le.2013) then                               
          if(c(26).gt.0) then                                              
            deduc = c(24)-min(d(50),max(c(24)-stded,0.0d0))        
            xitded = deduc                                                      
          else                                                                  
            deduc = stded                                                       
          endif                                                                 
        else if(law.ge.2014) then                                               
c 2014 N.C. itemized deductions are no longer identical to federal itemized dedu
c and are subject to certain limitations.                                       
          retax = d(51)
          if(law.ge.2018) retax = min(10.d3/sep,d(51))
          call stategifts(d,cash,asset)
c Schedule S uses the federal Schedule A amount through 2017.
          if(law.lt.2018.and.d(101).ge.1987d0.and.
     &       d(101).lt.2018d0) then
             gifts=giftded(d,c)
          else
c D-400 Schedule A excludes the 2020-21 federal cash election.
             base=max(0d0,fedagi)
c Option 79 can pair a 2014-17 state year with another federal limit.
             if(law.lt.2018) cash=min(cash,.5d0*base)
             call giftlimit(base,cash,asset,pchar1,pchar2)
             gifts=cash+asset
          endif
          xitded=min(20000.d0,d(56)+retax)+gifts
c New in 2015: N.C. itemized deductions now include medical and dental expenses.
          if(law.ge.2015.and.law.lt.2018) xitded=xitded+c(20)
c Schedule A lines 7b-7d use federal AGI before NC adjustments.
c S.L. 2020-58 applies the 7.5% floor to 2019 as well.
          if(law.ge.2018) xitded=xitded+
     &      max(0.d0,d(47)+d(48)+d(49)-.075d0*max(0.d0,fedagi))
          deduc = max(stded,xitded)                                             
        endif                                                                   
c no exemptions until 1990 and 2014+                                            
        exemp = 0.d0                                                            
c Option 74 takes the spouse off the federal return. law87 leaves
c c(68) at two, so count the exemptions the return claims.
        exn=c(68)
        if(int(d(2)).eq.2.and.d(101).ge.1987d0)
     &     exn=max(0d0,exn-extnd(74))
        if(law.ge.1990.and.law.le.1994) then                                    
c G.S. 105-134.6(c)(4) adds back the inflation in the federal
c exemption, its amount over $2,000, cut like the exemption the
c return claims (S.L. 1991-689, sec. 254, from 1991). It is the
c federal year's. Before federal 1989 keep the state year's amount.
           iyr = int(d(101))
           exemp = exn*xemp(law)
           if(iyr.ge.1989) then
              full = exem(iyr)
              addback = max(0d0,full-2000d0)
              exemp = exn*addback
c The 1990 law has no cut. Option 14 at 1 claims no exemption.
              if(exn*full.gt.c(83).and.(law.gt.1990.or.
     &           extnd(14).eq.1d0)) exemp = addback*c(83)/full
c At step 50 the worksheet rounds each federal exemption.
c Apply the statutory fraction to inflation before that rounding.
              if(law.gt.1990.and.int(extnd(88)).eq.1.and.
     &           in(iyr,2007,2009)) then
                 share=2d0/3d0
                 if(iyr.eq.2007) share=1d0/3d0
                 if(c(83).eq.exn*anint(full*share))
     &              exemp=exn*addback*share
              endif
           endif
        elseif(law.ge.1995.and.law.le.2013) then                                
c exemptions with federal AGI less than phaseout (Worksheet A)                  
c Through 2011 G.S. 105-134.6(c)(4a) adds back the inflation in the
c federal exemption, its amount over $2,000, less $250 in 1995 and
c $500 from 1996 below the income limit. It is the federal year's.
           iyr = int(d(101))
           addlow = xexemp(law,1)
           addback = xexemp(law,2)
           full = 0d0
           if(iyr.ge.1987) full = exem(iyr)
           if(law.le.2011) then
              cut = addback-addlow
              addback = max(0d0,full-2000d0)
              addlow = max(0d0,addback-cut)
           endif
c NC phaseout                                                                   
c D-401 gives surviving spouses the joint limit.
           exmphl=filing(mst,60000.,100000.,80000.,50000.)
c The larger exemption needs AGI "less than" the limit through 2011
c (S.L. 1995-42) and "up to" it from 2012 (S.L. 2011-145, 31A.1(c)).
           if(law.le.2011) then
              if(int(extnd(88)).gt.0) then
                 overlim=wdollar(cleanfagi(d,c),d).ge.exmphl
              else
                 overlim=.not.overcent(exmphl,cleanfagi(d,c))
              endif
           else
              overlim=overcent(cleanfagi(d,c),exmphl)
           endif
c exemptions with federal AGI greater than phaseout (Worksheet B)
           if(overlim) addlow = addback
           exemp = exn*addlow
c Scale the add-back by the federal exemption the return claims,
c after the federal phaseout, or none with 14=1.
c From 2012 G.S. 105-134.6(a1) gives the listed amount in full
c (S.L. 2011-145, 31A.1(c) and (f)), whatever the federal phaseout.
           if(law.le.2011.and.exn*full.gt.c(83))
     &        exemp = addlow*c(83)/full
        endif                                                                   
c deduc - additions to a federal taxable income                                 
c because of difference in ded and exp                                          
        deduc = deduc+exemp                                                     
                                                                                
c next line is for taxsim exemption amount                                      
        if(law.le.2011) exemp = c(83) - exemp                              
c  if federal taxable income is less than zero, a taxpayer                      
c  is required to enter negative amount                                         
        if(c(26).gt.0.) then                                               
          fedinc = fedagi-c(24)-c(83)
        else                                                                    
          fedinc = fedagi-c(3)-c(83)
c         if(law.eq.2008.and.d(51).gt.0)                                     
c    &fedinc=c(2)-(c(3)-min(d(51),500*d(7)))-c(83)         
        endif                                                                   
c G.S. 105-134.6(b)(6) and (22) apply per taxpayer, including
c a dependent filing a single return. Keep exemptions separate.
c https://www.ncleg.gov/Sessions/1989/Bills/House/PDF/H2138v3.pdf#page=3
c https://www.ncleg.gov/Sessions/2011/Bills/Senate/PDF/S267v5.pdf#page=4
        filers = max(1d0,d(7))
        pens = 0.                                                               
c There are no longer deductions for retirement benefits in 2014+               
        if(d(20)+d(72).gt.0.and.law.le.2013) then                         
          pens = filers
          if(d(9).gt.0) pens = d(9)                                       
          if(lone.gt.0) pens=1d0
        endif                                                                   
        taxinc = max(0.0d0,fedinc + deduc - d(22)-c(79)                 
     &   - min(d(20)+d(72),pens*2000.)) 
c For tax years beginning on or after January 1, 2012 and through December 31,20
c there is a deduction available for taxpayers who include net business income i
c as reported on the North Carolina individual income tax return.               
c The law allows a deduction of up to $50,000 of net business income            
c included in AGI that is not considered passive under the Internal Revenue Code
c In the case of a married couple filing a joint return where both spouses repor
c the maximum dollar amount applies separately to each spouse's net business inc
c not to exceed a total of $100,000.                                            
c Add up each spouse's own businesses. Slot 17 holds the profits of
c both, slot 216 the spouse's part of it. Alimony and other nonprop
c isn't business income. Nobody can use the part of the other's
c limit that the other doesn't need.
        adjbus = 0
        if (law.eq.2012.or.law.eq.2013) then
           busown=d(17)-d(216)+d(211)+d(212)
           busspo=d(216)+d(214)+d(215)
c Active S corporation income counts too. The input doesn't say
c which spouse has it, so take the one for whom it deducts more.
           scorp=0d0
c From federal year 1987 option 86 replaces it in income, so there
c is nothing to deduct.
           if(d(101).lt.1987d0.or.extnd(86).le.0d0) scorp=d(213)
           if(int(d(2)).eq.2) then
              adjbus=max(min(5d4,max(0d0,busown+scorp))
     &           +min(5d4,max(0d0,busspo)),
     &           min(5d4,max(0d0,busown))
     &           +min(5d4,max(0d0,busspo+scorp)))
           else
              adjbus=min(5d4,max(0d0,busown+busspo+scorp))
           endif
        endif
        agi = exss-d(22)-
     &  min(d(20)+d(72),pens*2000.)
c 2020 CARES Act                                                                
        if(law.eq.2020) then                                                    
           agi = agi + d(82) - ui
        endif                                                                   
        agi = agi + c(235)
        if(law.ge.2012)taxinc = max(0.0d0,agi - adjbus - deduc)                 
c 2018+ new Child Deduction                                                     
        chded = 0.                                                              
        mri=ifile(mst)
c G.S. 105-153.5(a1): each child with a federal child tax credit.
c Under option 79, apply the selected NC year's federal age rule
c on the age route so age and count routes agree.
        if(agevars) then
           nkid=numlt(17,d)
           if(law.eq.2021) nkid=numlt(18,d)
        else
           nkid=nfedctc(d)
        endif
        if(d(105).gt.0d0.and.d(101).ge.2005d0) nkid=0
        if(law.ge.2018.and.law.le.2021) then
c Recalculate only the child chart income, leaving Schedule A
c alone. Round once after including taxable benefits.
          if(law.eq.2020.and.int(d(101)).eq.2020.and.
     &       c(235).gt.0d0.and.c(79).gt.0d0.and.nkid.gt.0) then
             call kyncagi(d,c,fedagi,exss,scale,ui,.true.)
             fedagi=wcent(fedagi,d)
          endif
          chded=childnc(chd18(1,1,mri),6,fedagi,tol,d)*nkid
        elseif(law.ge.2022) then
          chded=childnc(chd22(1,1,mri),7,fedagi,tol,d)*nkid
        else
          chded=0.d0
        endif
        taxinc = max(0.d0,taxinc - chded)                                       
        if(law.le.1990) then                                                    
         if(mst.eq.4.or.mst.eq.7) then
           call look(tabh89,taxinc,2,n,statax,1.0d00,0.0d0,rt,d)             
         else if(mst.eq.1) then                                                 
           call look(tabs89,taxinc,2,n,statax,1.0d00,0.0d0,rt,d)             
         else                                                                   
           tax1 = taxinc * sep
           call look(tabm89,tax1,2,n,stat1,1.0d00,0.0d0,rt,d)
           statax = stat1/sep
         endif                                                                  
        else if(law.ge.1991.and.law.le.2000) then                               
         if(mst.eq.4.or.mst.eq.7) then                                          
           call look(tabh91,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)             
         else if(mst.eq.1) then                                                 
           call look(tabs91,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)             
         else                                                                   
           tax1 = taxinc * sep                                                  
           call look(tabm91,tax1,3,n,stat1,1.0d00,0.0d0,rt,d)                
           statax = stat1/sep                                                   
         endif                                                                  
        else if(law.ge.2001.and.law.le.2006) then                               
         if(mst.eq.4.or.mst.eq.7) then                                          
           call look(tabh01,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)             
         else if(mst.eq.1) then                                                 
           call look(tabs01,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)             
         else                                                                   
           tax1 = taxinc * sep                                                  
           call look(tabm01,tax1,4,n,stat1,1.0d00,0.0d0,rt,d)                
           statax = stat1/sep                                                   
         endif                                                                  
        else if(law.eq.2007) then                                               
         if(mst.eq.4.or.mst.eq.7) then                                          
           call look(tabh07,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)             
         else if(mst.eq.1) then                                                 
           call look(tabs07,taxinc,4,n,statax,1.0d00,0.0d0,rt,d)             
         else                                                                   
           tax1 = taxinc * sep                                                  
           call look(tabm07,tax1,4,n,stat1,1.0d00,0.0d0,rt,d)                
           statax = stat1/sep                                                   
         endif                                                                  
        else if(law.ge.2008.and.law.le.2013) then                               
         if(mst.eq.4.or.mst.eq.7) then                                          
           call look(tabh08,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)             
         else if(mst.eq.1) then                                                 
           call look(tabs08,taxinc,3,n,statax,1.0d00,0.0d0,rt,d)             
         else                                                                   
           tax1 = taxinc * sep                                                  
           call look(tabm08,tax1,3,n,stat1,1.0d00,0.0d0,rt,d)                
           statax = stat1/sep                                                   
         endif                                                                  
        else if(law.ge.2014) then                                               
c flat 5.8% rate for 2014 and 5.75% rate for 2015 and 2016,5.499% for 2017      
           rt=rt14(law)
           statax=rt*taxinc
        endif                                                                   
      endif                                                                     
                                                                                
c Income tax surtax, 2009-2010. G.S. 105-134.2A (S.L. 2009-451,
c 27A.1(b)) starts each rate over its limit. Leave out TAXSIM's
c $.001 dividend. D-400 line 13 is in whole dollars.
      if(law.ge.2009.and.law.le.2010) then
        tested = taxinc
        if(int(extnd(88)).gt.0) then
          tested = wdollar(tested,d)
        else
          tested = wcent(tested,d)
        endif
        start = filing(mst,60000.,100000.,80000.,50000.)
        if(tested.gt.2.5d0*start) then
          statax = 1.03*statax
        elseif(tested.gt.start) then
          statax = 1.02*statax
        endif
      endif
c G.S. 105-147(22). Both spouses elect the same method.
c Compare again on a tie or a step over $2 (option 52).
      trial=0
      won=.false.
      if(fdiff.eq.0d0.or.abs(fdiff).gt.2d0) trial=1
  120 if(law.le.1988.and.mst.eq.2) then
c The federal standard trial can omit expenses. Keep it apart
c from federal itemization and the state-only Schedule A trial.
        election=1
        if(d(4).eq.-1d0) election=2
        if(d(254).eq.1d0) election=3
        if(trial.eq.0.and.tied(election)) trial=1
        if(trial.eq.0) won=itemize(election)
        if(trial.eq.3) won=.true.
        useitem=trial.eq.1.or.(mod(trial,3).eq.0.and.won)
        taxyh=max(0d0,yh-merge(xh,sth,useitem)-eh)
        taxyw=max(0d0,yw-merge(xw,stw,useitem)-ew)
        call look(tab77,taxyh,5,n,staxh,1d0,0d0,hrt,d)
        call look(tab77,taxyw,5,n,staxw,1d0,0d0,wrt,d)
        taxinc=taxyh+taxyw
        statax=staxh+staxw
      endif
      taxbc = statax
c Credits                                                                       
      credit = 0.                                                               
      lcred = 0.                                                                
      hcred = 0.                                                                
      wcred = 0.                                                                
c G.S. 105-151.11. Through 1988 an eligible child was under 15.
      chcr=0d0
      if(law.ge.1981.and.law.le.1988) then
         ncare=min(2,numlt(13,d))
         if(agevars) ncare=min(2,numlt(15,d))
         chcr=.07d0*min(ncare*child(law),d(64))
      endif
c S.L. 1985-656 sec. 12 uses net taxable income. Keep the AGI
c test for separate filers. S.L. 1987-1039 sec. 1 combines spouses
c in 1988 and excludes gross income above $30,000.
      if(law.ge.1986.and.law.le.1988.and.d(105).eq.0d0) then
        gross=0d0
        if(law.eq.1988.and.sep.eq.1) then
c G.S. 105-141(a). Count gains before losses. Slot 17 includes
c both spouses, so restore each loss separately.
          amount=agi-min(0d0,d(17)-d(216))
     &       -sum(min(0d0,d(211:216)))
     &       -sum(min(0d0,d([20,21,79,85,86])))
     &       +max(0d0,d(68))+max(0d0,d(70))-max(c(5),c(6))
          if(int(extnd(88)).gt.0) then
            gross=wdollar(amount,d)
          else
            gross=wcent(amount,d)
          endif
        endif
        if(gross.gt.30000d0) then
          lcred=0d0
        else if(mst.ne.2) then
          lcred=nclow(merge(agi,taxinc,sep.eq.2))
          statax=max(statax-lcred,0.0d0)                                        
          credit = credit + lcred                                               
        else if(law.eq.1988) then
c Claim it on either return or half on each. Choose the smallest
c balance after the care credit, which only one spouse can use.
          lcred=nclow(taxinc)
          best=huge(best)
          do i=0,2
            part=.5d0*i*lcred
            hbal=max(0d0,staxh-part)
            wbal=max(0d0,staxw-(lcred-part))
            owed=hbal+wbal-min(chcr,max(hbal,wbal))
            if(owed.lt.best) then
              best=owed
              hcred=part
              wcred=lcred-part
            endif
          enddo
          staxh=max(0d0,staxh-hcred)
          staxw=max(0d0,staxw-wcred)
          credit=credit+lcred
        else
          hcred=nclow(taxyh)
          staxh=max(staxh-hcred,0.0d0)                                          
          credit = credit + hcred                                               
          wcred=nclow(taxyw)
          staxw=max(staxw-wcred,0.0d0)                                          
          credit = credit + wcred                                               
        endif                                                                   
      endif
c G.S. 105-151.11. S.L. 1981-899 through repeal by 2013-316.
      if(law.ge.1981.and.law.le.1988) then
         if(mst.eq.2) chcr=min(chcr,max(staxh,staxw))
      elseif(law.ge.1989.and.law.le.2013.and.c(176).gt.0d0) then
c S.L. 1989-728 sec. 1.16 requires eligibility under IRC 21.
c Use Form 2441 line 3 expenses with the state's own cap.
         ncare=numlt(13,d)
         nyoung=numlt(7,d)
c dep13 spans both rates. With counts alone, only dep6
c identifies younger children. Age six requires individual ages.
         if(depvars) nyoung=int(d(210))
         cost=min(min(2,ncare)*child(law),d(64))
c D-400TC Part 2 splits expenses by age. With one total assume
c equal spending per eligible child, using the ages supplied.
         young=cost*nyoung/max(1,ncare)
         oldrate=.07d0
         youngrate=.10d0
         if(law.ge.1994) then
c S.L. 1993-432 sec. 1. The CSV reader can map a surviving
c spouse to head of household. Use the joint band in that case.
            ms=mst
            if(isexe.and.x(4).eq.5d0) ms=5
            caretab(1,1)=filing(ms,15000.,25000.,20000.,12500.)
            caretab(1,2)=filing(ms,24000.,40000.,32000.,20000.)
            caretab(1,3)=1d20
c Remove the synthetic dividend before testing federal AGI.
c childnc keeps the inclusive endpoints and option 88 steps.
            call kyncagi(d,c,fedagi,exss,scale,ui,.false.)
            tol=64d0*epsilon(1d0)*(scale+abs(fedagi-exss))
            caretab(2,:)=(/.09d0,.08d0,.07d0/)
            oldrate=childnc(caretab,3,fedagi,tol,d)
            caretab(2,:)=(/.13d0,.115d0,.10d0/)
            youngrate=childnc(caretab,3,fedagi,tol,d)
         endif
         chcr=young*youngrate+(cost-young)*oldrate
      endif
      chcr=min(chcr,statax)
      statax = max(0.0d0,statax - chcr)                                         
      credit = credit + chcr                                                    
c Credit for solar heating, cooling, or hot water systems                       
c This credit was repealed in 1992                                              
      if(law.le.1991) then                                                      
        ecred = min(1000.0d0,.25*d(38))                                      
        if(law.le.1988.and.mst.eq.2) then                                       
c Apply the household care credit once to the larger balance.
            if(staxh.gt.staxw) then
               staxh=staxh-chcr
            else
               staxw=staxw-chcr
            endif
            if(staxh.gt.staxw)staxh = max(staxh-ecred,0.0d0)                    
            if(staxw.ge.staxh)staxw = max(staxw-ecred,0.0d0)                    
            statax = staxh+staxw                                                
            rt=max(hrt,wrt)
        endif                                                                   
        statax = max(0.0d0,statax-ecred)                                        
        credit = credit + ecred                                                 
      endif                                                                     
c Compare balances after credits. Repeat only if itemizing wins,
c so the reported income, tax and credits follow the election.
      if(law.le.1988.and.mst.eq.2) then
        if(trial.eq.1) then
          itemdue=statax
          trial=2
          goto 120
        else if(trial.eq.2) then
          won=itemdue.lt.statax-64d0*spacing(statax)
          if(fdiff.eq.0d0) then
            itemize(election)=won
            tied(election)=abs(itemdue-statax).le.64d0*spacing(statax)
          endif
          trial=3
          if(won) goto 120
        endif
      endif
c  Tax Credit for children 1995-2017 repealed in 2018                           
      chld = 0.                                                                 
      if(law.ge.1995.and.law.le.2017) then                                      
        ms=mst
        if(isexe.and.x(4).eq.5d0) ms=5
        ind=int(filing(ms,1.,2.,3.,4.))
c From 2016 kyncagi already cleaned the federal AGI above.
        if(law.lt.2016) then
           fedagi=cleanfagi(d,c)
           tol=childtol(d,c,law,.false.,0d0)
        endif
c Former G.S. 105-151.24 had strict AGI limits through 2013.
        if(law.le.2013.and.fedagi-ch95(ind).lt.-tol) then
c IRC 151(c)(1)(B) covered children under 19. Student status
c is unknown. S.L. 2003-284 switched to the federal CTC.
           nkid=ndeplt(19,d)
           if(law.ge.2003) nkid=nfedctc(d)
           chld=nkid*ctc95(law)
        endif
        if(law.ge.2014) then                                                    
          if(fedagi-chlow(ind).le.tol) then
             chld=nfedctc(d)*125
          else if(fedagi-chhigh(ind).le.tol) then
             chld=nfedctc(d)*ctc95(law)
          endif
        endif
c S.L. 2003-284 requires a federal credit after phaseout,
c before the tax limit. Option 79 can shift the state year.
c No federal CTC before 1998, and 2021 uses chcr1 instead.
        if(law.ge.2003.and.d(101).ge.1998.and.d(101).ne.2021) then
c Income of exactly the last dollar can be a sum of several inputs
c and leave a trace of credit. A cent below, half a mill is left.
c The federal credit runs to zero in a straight line, but by the
c form it ends $1,000 earlier, where the line still has $50. So if
c the form gives none at either end of a marginal step, the step
c keeps the state credit as the return has it. Option 88 follows the
c form.
           gone=ctcred.lt.1d-6
           none=ctcred.lt.50d0-1d-6
           if(int(extnd(88)).ne.1.and.fdiff.ne.0d0.and.
     &        none.and.formno) gone=ended
           if(fdiff.eq.0d0) ended=gone
           if(fdiff.eq.0d0) formno=none
           if(gone) chld=0d0
        endif
c The child tax credit is nonrefundable.
        if(d(105).gt.0d0.and.d(101).ge.2005d0) chld=0d0
        chld=min(statax,chld)
        statax = max(0.0d0,statax-chld)                                         
        credit = credit + chld                                                  
      endif                                                                     
c Credit for charitable contributions since 1997                                
c This credit can be claimed ONLY by taxpayers who claim                        
c the standard deduction on their federal form                                  
c Credit for Charitable contributions for those who do not itemize their        
c deductions no longer in 2014                                                  
      if((law.ge.1997.and.law.le.2013).and.c(26).lt.1.) then               
         contr = max(0.0d0,d(58)+d(59) - .02*c(2))                   
         if(law.le.1998) then                                                   
            contr = .0275*contr                                                 
         else                                                                   
            contr = .07*contr                                                   
         endif
         contr=min(statax,contr)                                                                  
         statax = max(0.0d0,statax - contr) 
         credit = credit + contr                                                
      endif                                                                     
c EITC starting 2008 and through 2013                                           
      earncr = 0.                                                               
      if(law.ge.2008.and.law.le.2013) earncr = eicr(law) * c(59)           
c new in  2014 -- no longer State Earned Income Tax Credit                      
      statax = statax - earncr                                                  
      credit = credit + earncr      
      return                                                                    
      contains

c Each spouse uses the same inclusive low-income credit bands.
      double precision function nclow(income)
      double precision income,tested
      if(int(extnd(88)).gt.0) then
         tested=wdollar(income,d)
      else
         tested=wcent(income,d)
      endif
      nclow=0d0
      if(tested.le.15000d0) nclow=15d0
      if(tested.le.10000d0) nclow=20d0
      if(tested.le.5000d0) nclow=25d0
      end function nclow
      end subroutine nctax77

      subroutine nctax22(d,c,statax,law)
c 2024 rt14 from str 8nov2023 page9
c other values unchanged                                  
      implicit double precision (A-H,O-Z)                                       
      parameter(last=2025,las=1)
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      dimension d(255),c(255)                                           
      dimension rt14(2022:last) 
      dimension chd22(2,7,3)                                       
      integer ch,sep,ifile(7)
      data ifile/1,2,1,3,1,1,3/                                                            

      data chd22/
     s   20000.d0,3000.d0, 30000.d0,2500.d0,40000.d0,2000.d0,          
     s   50000.d0,1500.d0, 60000.d0,1000.d0,70000.d0, 500.d0,   
     s   1.e20,      0.d0,             
     m   40000.d0,3000.d0, 60000.d0,2500.d0, 80000.d0,2000.d0,          
     m  100000.d0,1500.d0,120000.d0,1000.d0,140000.d0, 500.d0,   
     m   1.e20,      0.d0,             
     h   30000.d0,3000.d0, 45000.d0,2500.d0, 60000.d0,2000.d0,          
     h   75000.d0,1500.d0, 90000.d0,1000.d0,105000.d0, 500.d0,   
     h   1.e20,      0.d0/ 

c "income tax rate of" in D-401 instructions           
      data rt14 /.0499d0,.0475d0,.045d0,.0425d0/         

      rt = 0.                                                                   
      mst = int(d(2))                                                        
c D-401 uses joint standard and child deductions for survivors.
      if(mst.eq.4.and.mstsurv(mst).eq.5) mst=2
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          

c D-400 line 6 and Schedule S. Mortgage interest belongs on A.
      call kyncagi(d,c,fedagi,exss,scale,ui,.false.)
      tol=64d0*epsilon(1d0)*(scale+abs(fedagi-exss))
      agi=exss-d(22)+c(235)
      ch = min(int(d(8)),2)                                                                    

c standard deduction chart in D-401 instructions                                                  
      if(mst.eq.1) then                                                       
         stded=12750d0                                                       
      else if(mst.eq.4.or.mst.eq.7) then                                      
         stded=19125d0                                                       
      else                                                                    
         stded=25500d0/sep                                                   
      endif                                                                   

c S.L. 2026-31 sec. 12 adopts the 2025 Schedule A line 5e limit.
c Use real estate taxes paid. Federal SALT (c(215)) can omit
c them or include income taxes. CSV has no foreign exclusions.
      saltlim=10000.d0
      if(law.eq.2025) then
         excess=max(0.d0,fedagi-500000.d0/sep)
         saltlim=max(10000.d0,40000.d0-.30d0*excess)
      endif
      retax=min(d(51),saltlim/sep)
      call stategifts(d,cash,asset)
      call giftlimit(max(0d0,fedagi),cash,asset,pchar1,pchar2)
      xitded=min(20000.d0,d(56)+retax)+cash+asset
c Schedule A lines 7b-7d use federal AGI before NC adjustments.
      xitded=xitded+
     &  max(0.d0,d(47)+d(48)+d(49)-.075d0*max(0.d0,fedagi))
      deduc=max(stded,xitded)
      taxinc=max(0.d0,agi-deduc)

c Child Deduction                                                     
      chded = 0.                                                              
      mri=ifile(mst)
c G.S. 105-153.5(a1): each child with a federal child tax credit.
c Under option 79, apply the selected NC year's federal age rule.
      if(agevars) then
         nkid=numlt(17,d)
      else
         nkid=nfedctc(d)
      endif
      if(d(105).gt.0d0.and.d(101).ge.2005d0) nkid=0
      chded=childnc(chd22(1,1,mri),7,fedagi,tol,d)*nkid
      taxinc = max(0.d0,taxinc - chded)                                       
      rt=rt14(law)
      taxbc=rt*taxinc
      statax=taxbc
c Credits                                                                       
      credit = 0.                                                               
      return                                                                    
      end                                                                       

      double precision function childnc(table,n,agi,tol,d)
c The NC child chart includes its upper endpoints. Only at a tie,
c pass the last value in the band to tablki's strict comparison.
c Keep its ordinary interpolation and option 88 everywhere.
      implicit double precision (a-h,o-z)
      dimension table(2,n),d(255)
      y=agi
      do i=1,n-1
         if(abs(agi-table(1,i)).le.tol) then
            y=nearest(table(1,i),-1d0)
            exit
         endif
      enddo
      childnc=tablki(table,n,y,d)
      end

      subroutine kyncagi(d,c,fedagi,exss,scale,ui,giftlookup)
c Federal AGI with and without taxable Social Security for the
c KY and NC income tests. Leave the federal return untouched.
      implicit double precision (a-h,o-z)
      logical giftlookup
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      common/xcom/x(55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      dimension d(255),c(255)
      double precision income,loss
      integer year
      year=int(d(101))
c law60/law79 (<=1986), law87 (2001-02) and PUF
c already remove TAXSIM's .001 dividend offset federally.
      extra=0d0
      if(.not.ispuf.and.c(4).ne.0d0.and.
     &   year.gt.1986.and.year.ne.2001.and.year.ne.2002)
     &   extra=.001d0
      ui=c(78)
      gain=c(6)
      fedagi=c(2)-extra
      exss=fedagi-c(79)
c law79 retains income before adjustments, gains, UI and benefits
c in c(65). Removing the dividend can also reduce the loss allowed
c against that income and the taxable part of unemployment.
      if(year.le.1986) then
         income=c(65)-extra
         gain=max(gain,-max(0d0,income))
         exss=income-c(17)+gain
         if(year.ge.1979.and.extra.ne.0d0.and.ui.gt.0d0) then
            base=20000d0
            if(d(2).eq.2d0) base=25000d0
            if(year.ge.1982) then
               base=12000d0
               if(d(2).eq.2d0) base=18000d0
            endif
            if(d(2).eq.6d0) base=0d0
            ui=min(d(82),.5d0*max(0d0,d(82)+exss-base))
         endif
         exss=exss+ui
         fedagi=exss+c(79)
      endif
c Rebuild income before benefits with the actual line 10b gift.
      gift=0d0
      if(year.eq.2020.and.c(26).eq.0d0) gift=c(235)
c c(2) includes benefits. When they are large, subtracting
c c(79) can lose the cents needed for Kentucky's income test.
c No federal slot retains AGI before benefits. Use the allowed
c gains, Schedule E, UI and adjustments from this federal pass.
      if(c(79).gt.0d0.and.year.ge.1987) then
         if(year.ge.2021.and.c(226).gt.0d0) then
            business=eblf(year,d)/stflate(d)
         else
            business=d(17)+d(211)+d(214)+d(212)+d(215)+c(8)
         endif
         exss=d(11)+(c(4)-extra)+d(14)+d(20)+d(22)+d(23)+d(72)
     &       +gain+d(21)+d(24)+d(19)+d(224)+business+ui
     &       -c(17)-gift
      endif
c law87 can take the separate filer's benefits directly instead.
      if(extra.ne.0d0.and.c(79).gt.0d0.and..not.
     &   (extnd(86).gt.0d0.and.d(3).eq.2d0.and.
     &    year.ge.1987.and.year.le.2023)) then
c IRC 86. tax01 reuses c(152), so recover provisional income
c from AGI. Keep the federal base (option 17) and .85 precision.
         provisional=exss+.5d0*c(84)
c 2020 Benefits Worksheet line 6 deducts Form 1040 line 10b.
c Apply it to the 2020 child and family lookups. Keep gross UI.
         if(year.eq.2020) then
            if(.not.giftlookup) provisional=provisional+gift
            provisional=provisional+d(82)-ui
         endif
         if(year.le.1986) then
c In 1984-86 add back the two-earner deduction. law79 keeps
c the worksheet base local, including option 17's indexation.
            provisional=provisional+c(32)
            base=filing(int(d(2)),25000.,32000.,25000.,0.)
            if(extnd(17).ne.0d0) base=base*xndxa(year)/xndxa(1984)
         else
            base=c(203)
         endif
         excess=max(0d0,provisional-base)
         ss=.5d0*min(c(84),excess)
         if(year.ge.1994) then
            width=filing(int(d(2)),9000.,12000.,9000.,0.)
            ss=min(.85*c(84),min(ss,.5d0*width)
     &         +.85*max(0d0,excess-width))
         endif
         fedagi=exss+ss
      endif

c Absolute AGI terms before netting, excluding taxable benefits.
      scale=abs(d(20))+abs(d(72))
     &     +abs(d(21))+abs(d(22))+abs(d(23))+abs(d(24))
     &     +abs(d(19))+abs(d(224))+abs(ui)+abs(c(17))+gift
      if(year.eq.1981.and.c(4).gt.0d0.and.d(14).lt.0d0) then
         div=d(176)+d(177)
         if(div.le.0d0) div=d(12)
         scale=scale+abs(div-merge(0d0,.001d0,ispuf))+abs(d(14))
      else
         scale=scale+abs(c(4)-extra)
         if(year.ne.1981) scale=scale+abs(d(14))
      endif
      scale=scale+abs(x(11))+abs(x(12))
     &     +abs(d(85)-x(11))+abs(d(86)-x(12))
c Test the loss after law79's long-term fraction, before the
c dollar and income limits. A fraction alone leaves both sides
c of an offsetting pair in the calculation.
      loss=c(5)
      if(year.le.1986) then
         if(loss.lt.0d0.and.d(70).lt.0d0)
     &      loss=loss-.5d0*max(loss,d(70))
         fraction=.4d0
         if(year.eq.1977) fraction=.5d0
         scale=scale+fraction*abs(d(18))
      endif
      if(loss.lt.gain.or.(year.le.1986.and.
     &   d(68)*d(70).ge.0d0)) then
         scale=scale+abs(gain)
      else
         scale=scale+abs(d(68))+abs(d(70))
         if(year.ge.1997) scale=scale+abs(d(18))
      endif
c Use the same state dollars for the Form 461 loss and scale.
      if(year.ge.2021.and.c(226).gt.0d0) then
         scale=scale+abs(eblf(year,d)/stflate(d))
      else
         schedc=abs(d(211))+abs(d(212))+abs(d(214))+abs(d(215))
         scale=scale+schedc
         scale=scale+abs(d(17)-d(216))+abs(d(216))
         if(year.le.1986) then
c law79 adds S corporations separately from Schedule E even with 86.
            scale=scale+abs(c(8))+abs(d(213))
         else if(extnd(86).gt.0d0) then
            scale=scale+abs(c(8))
         else if(extnd(89).gt.0d0) then
            scale=scale+abs(d(79)-x(17)-x(3)-x(23))
     &           +abs(x(17))+abs(x(3))+abs(x(23))+abs(d(213))
         else
            scale=scale+abs(d(79))+abs(d(213))
         endif
      endif
      end
