c This is the fixed format Fortran-90 source code for TAXSIM 
c as compiled 2026120313. It is copyright 2023 by NBER and
c Daniel Feenberg. Please do not pass along to other users.
c Refer potential users to feenberg@nber.org for their own
c copy.

c Documentation is at http://taxsim.nber.org

c Bug reports and suggestions for improvement are always welcome.

c Thank you

c Daniel Feenberg
c +1 617-617-682-6204

c feenberg@nber.org

c Household income for d(159). The marginal pass can also use
c this calculation when the increment is not all income.
      double precision function hhincome(d)
      implicit double precision(a-h,o-z)
      dimension d(255)
      hhincome = d(11) + d(12)  + d(19)  + d(20)
     &          + d(82)  + d(91)  + d(41)
     &          + d(14) + d(23)
     &          + max(0d0,
     &            d(211) + d(213)  + d(214)
     &          + d(215) + d(212)) + d(17) + d(79)
     &          + max(d(68)+d(70),0.d0)
      end

      subroutine splithw(d,c,agih,agiw)
      implicit double precision(a-h,o-z)
      dimension d(255),c(255)
c subroutine divides agi into agih and agiw. 
      if(int(d(2)).eq.2) then
          schch = d(17)-d(216)
          schcs = d(216)
          seih = d(212)+d(213)+schch
          seis = d(214)+d(215)+schcs
          seitot = seih+seis
          secah = 0.d0
          secas = 0.d0
          if(c(175).gt.0.d0) then
             if(seitot.gt.0.d0) then
                secah = c(175)*seih/seitot
                secas = c(175)*seis/seitot
             else
                secah = 0.5d0*c(175)
                secas = 0.5d0*c(175)
             endif
          endif
          hinc = max(0.d0,d(85)+seih-secah)
          sinc = max(0.d0,d(86)+seis-secas)
          cinc =0.5d0*max(0.d0,(c(2)-hinc-sinc))
          agih = hinc+cinc
          agiw = sinc+cinc
      else
          agih=c(2)
          agiw=0d0
      endif
      return
      end
      double precision function ceil(x)
c Function ceil returns x or ceiling(x) depending on extnd(88)
      implicit double precision(a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      if(int(extnd(88)).eq.1) then 
         ceil=ceiling(x)
      else
         ceil=x
      endif
      return
      end

      double precision function rup(a,h)
c function rup rounds a up to a multiple of h and non-negative if extnd88ne0
      implicit double precision (a-h,o-z)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      if(int(extnd(88)).eq.0.d0) then
        rup=max(a,0.d0)
      else
        rup=max(0.d0,ceiling(a/h)*h)
      endif
      return
      end

      double precision function sern(d)
c function sern returns lessor of earning taxpayer or spouse
      implicit double precision(a-h,o-z)
      common/mrhc/mrh
      dimension d(255)
      if(mrh.eq.1) then 
         earnt = max(0.d0,d(85)+d(211)+d(212))
         earns = max(0.d0,d(86)+d(214)+d(215))
      else
         earnt=d(85)
         earns=d(86)
      endif
      
      if(int(d(2)).eq.2.and.d(85)+d(86).gt.0.d0) then 
         sern=min(earnt,earns)
         return
      else
         sern=earnt
      endif
      return
      end

      integer function itwn(i,imin,imax)
c funtion itwn returns i between imin and imax
      itwn=min(imax,max(i,imin))
      return
      end
c                                                                               
c  Subroutines from Statutil                                                    
c                                                                               
      double precision function socsec(data,comnew,law)                         
c function socsec (obsolete) for fica tax calculation
      implicit double precision (A-H,O-Z)                                       
      dimension data(255),comnew(255),rate(1977:2025),ceil(1977:2029)           
      data rate                                                                 
     *      /      .0585d0,.0605d0,.0613d0,.0613d0,                             
     *     .0665d0,.0670d0,.0670d0,.0700d0,.0705d0,                             
     *     .0715d0,.0715d0,.0751d0,.0751d0,21*.0765d0,                          
     *       2*.0565d0,13*.0765d0/                                              
      data ceil                                                                 
     *     /       16500.d0, 17700.d0, 22900.d0, 25900.d0,                      
     *   29700.d0, 32400.d0, 35700.d0, 37800.d0, 39600.d0,                      
     *   42000.d0, 43800.d0, 45000.d0, 48000.d0, 51300.d0,                      
     *   53400.d0, 55500.d0, 57600.d0, 60600.d0, 61200.d0,                      
     *   62700.d0, 65400.d0, 68400.d0, 72600.d0, 76200.d0,                      
     *   80400.d0, 84900.d0, 87000.d0, 87900.d0, 90000.d0,                      
     *   94200.d0, 97500.d0,102000.d0,106800.d0,106800.d0,                      
     *  106800.d0,110100.d0,113700.d0,117000.d0,118500.d0,                      
     *  118500.d0,127200.d0,128700.d0,132900.d0,137700.d0,                      
     *  142800.d0,147000.d0,153600.d0,159300.d0,165300.d0,                      
     *  171300.d0,177300.d0,183600.d0,190200.d0/                                
c actual amounts through 2022 (03.21.2022)                                      
      mst = int(data(2))                                                             
      if(mst.eq.2) then                                                         
         fica =  (min(data(85),ceil(law))+min(data(86),ceil(law)))*             
     &              rate(law)   
         if(data(85).gt.ceil(law))                                              
     &   fica = fica + (data(85)-ceil(law))*.0145                               
         if(data(86).gt.ceil(law))                                              
     &   fica = fica + (data(86)-ceil(law))*.0145                               
      else                                                                      
         fica = min(data(11),ceil(law))*rate(law)                               
         if(data(11).gt.ceil(law))                                              
     &   fica = fica + (data(11)-ceil(law))*.0145                               
      endif                   
c      socsec =  fica + data(43)+data(44)                                       
c c175 = setax in sstax                                                         
       socsec =  fica + comnew(175)+data(44)                                    
c Additional 0.9% Medicare Tax on Earned Income                                 
       if(law.ge.2013) socsec = socsec + comnew(180)                            
      return                    
      end                                                                       
                                                                                
      subroutine tplus(table,y,ntab,ii,statax,aif,data2,rt,data)                 
      implicit double precision (A-H,O-Z)                                       
c aif=annual inflation factor if indexed,otherwise 1.                           
      common/times/z,p,txrate,h                                                 
      common/x/ct                                                               
c data2=marital status if income splitting is allowed,otherwise 0.                  
      dimension table(3,ntab),data(255)                                         
      integer d2 
c These lines are in here to avoid unused variable errors                          
      d2 = int(data2)
      dummy=data(1)                                                                
      ii=1
      ajnt=1.                                                                   
      if(d2.eq.2.or.d2.eq.5)ajnt=2                                              
      y1=max(y/aif/ajnt,0.0d0)            
      statax=0.                                                                 
      rt=0.                                                                     
      if(y1.lt.table(1,1)) then
        statax=aif*ajnt*table(2,1)*y1/100.d0
      else
         do 10 i=2,ntab     
            ii=i    
            if(y1.lt.table(1,i)) exit                                         
10       continue   
         yleft=y1-table(1,ii-1)
         statax=table(3,ii)
         statax=statax+table(2,ii)*yleft/100.d0
         statax=aif*ajnt*statax
      endif
c     calculating marginal tax rate                                             
      rate=table(2,ii)/100.d0
      rt=rate                                          
c2     format(a8,3f8.2,f6.0,f4.0,f12.0)
      return                                                                    
      end                 
                                                      
      double precision function disap(y,alow,ahigh)                             
      implicit double precision (A-H,O-Z)                                       
      if(ahigh.le.alow) then                                                    
         write(*,*) 'TAXSIM:never,in disap',alow,ahigh                                        
      continue                                                                  
      endif                                                                     
      disap=1.-min(max(((y-alow)/ahigh-alow),0.0d0),1.0d0)                      
      return                                                                    
      end                                                                       
      double precision function xif(logic,real)                                 
      implicit double precision (A-H,O-Z)                                       
      logical logic                                                             
      xif=0.                                                                    
      if(logic) xif=real                                                        
      return                                                                    
      end                                                                       
                                                                                
      double precision function tablk(table,n,y,data)                           
      implicit double precision (A-H,O-Z)                                       
      dimension table(2,n),data(255)
      do 200 j=1,n                                                              
      num=j                                                                     
      if(j+1.ge.n) goto 2                                                       
      if(table(1,j+1).le.table(1,j)) then                                       
        write(*,*)'TAXSIM: tablk',table(1,j),table(1,j+1)
        write(*,*)'law,state',int(data(6)),int(data(101)),
     & int(data(100))
        write(*,*)'table',(table(2,k),k=1,n)
       call backtrace()
       stop 100
      endif                   
   2  if(y.lt.table(1,j)) go to 210                                             
  200 continue                                                                  
      tablk=0.                                                                  
  210 tablk=table(2,num)
      return                                                                    
      end                                                                       
                                                                                
      double precision function tablki(table,n,y,data)                          
      implicit double precision (A-H,O-Z)                                       
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      dimension table(2,n),data(255)
c table(1,i) threshold, table(2,i) amount up to threshold
      if(table(1,n).le.1d19) then
         write(*,*)'TAXSIM: check last n=',n,'table='
         do i=1,n
            write(*,*)i,sngl(table(1,i)),sngl(table(2,i))
         enddo 
         call backtrace()
         stop 229
      endif
      do 200 j=1,n                                                              
      num=j       
      if(j+1.ge.n) goto 2                                                       
      if(table(1,j+1).lt.table(1,j)) then                                       
        write(*,*) 'TAXSIM: check monotonic in tablki', j,
     & sngl(table(1,j)),sngl(table(1,j+1)),int(data(6))                 
      if(extnd(30).eq.200) then 
         do ii=1,n
               write(*,*)"d5",ii,sngl(table(:,ii))
         enddo
      endif
       call backtrace()
      stop 109
      endif     
      if(extnd(30).eq.200)
     & write(*,*)'u11',j,int(y),y.lt.table(1,j),sngl(table(1,j))
   2  if(y.lt.table(1,j)) go to 210                                             
  200 continue                        
      w=-1.d0                   
  210 continue
      if(extnd(30).eq.200)write(*,*)'unum',num,table(2,num)
c Above the last finite threshold, use the open-ended band's
c amount even if more slots follow.
      if(num.eq.1.or.table(1,num).gt.1d19) then
         tablki = table(2,num)
      else
         w=(y-table(1,num-1))/(table(1,num)-table(1,num-1))
         if(table(2,num).gt.table(2,num-1)) then                                
           tablki = (1-w)*table(2,num-1) + w*table(2,num)
         else                                                                   
           tablki = (1-w)*table(2,num) + w*table(2,num-1)
         endif                        
      endif
      if(int(extnd(88)).gt.0) tablki=table(2,num)
      return                                                                    
      end                                                                       

      double precision function tablk2(table,n,y,data)                          
      implicit double precision (A-H,O-Z)                                       
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      dimension table(2,n),data(255)
      do 200 j=1,n                                                              
      num=j                                                                     
      if(j+1.ge.n) goto 2                                                       
      if(table(1,j+1).le.table(1,j)) then                                       
        write(*,*) 'TAXSIM: in tablki',
     & table(1,j),table(1,j+1),data(6)                 
      endif     
   2  if(y.lt.table(1,j)) go to 210 
  200 continue                                                                  
  210 if(num.eq.1) then                                                         
         tablk2 = table(2,num)                                                  
      else if(num.lt.n) then                                                    
         w = (y-table(1,num-1))/(table(1,num)-table(1,num-1))                   
         if(table(2,num).gt.table(2,num-1)) then                                
           tablk2 = w*table(2,num-1) + (1-w)*table(2,num)                       
         else                                                                   
           tablk2 = w*table(2,num) + (1-w)*table(2,num-1)                       
         endif                                                                  
      else if(num.eq.n) then                                                    
         tablk2=table(2,num)                                                    
      endif                     
c      write(*,*)' u0',num,sngl(table)
      if(int(extnd(88)).gt.0) tablk2 = table(2,max(1,num-1))
      return                                                                    
      end                                                                       

      double precision function tablk3(table,n,y,data)                          
      implicit double precision (A-H,O-Z)                                       
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      dimension table(2,n),data(255)
      do 200 j=1,n                                                              
      num=j                                                                     
      if(j+1.ge.n) goto 2                                                       
      if(table(1,j+1).le.table(1,j)) then                                       
        write(*,*) 'TAXSIM: in tablk3',
     & table(1,j),table(1,j+1),data(6)                 
      endif     
   2  if(y.lt.table(1,j)) go to 210 
  200 continue                                                                  
  210 if(num.eq.1) then                                                         
         tablk3 = table(2,num)                                                  
      else if(num.lt.n) then                                                    
         w = (y-table(1,num-1))/(table(1,num)-table(1,num-1))                   
         if(table(2,num).gt.table(2,num-1)) then                                
           tablk3 = w*table(2,num-1) + (1-w)*table(2,num)                       
         else                                                                   
           tablk3 = w*table(2,num) + (1-w)*table(2,num-1)                       
         endif                                                                  
      else if(num.eq.n) then                                                    
         tablk3=table(2,num)                                                    
      endif                     
      if(int(extnd(88)).gt.0) tablk3 = table(2,max(1,num))
      return                                                                    
      end                                                                       

      function lastk()                                                          
      implicit double precision (A-H,O-Z)                                       
      lastk=13                                                                  
      return                                                                    
      end                                                                       
      double precision function sorm(mart,a,b)                                  
      implicit double precision (A-H,O-Z)                                       
c     this subroutine determines married or single status                      
      sorm=a                                                                    
      if(mart.eq.2.or.mart.eq.3.or.mart.eq.6)sORM=b                             
      return                                                                    
      end                                                                       
                                                                                
      double precision function keoles(data,comnew,lawyr)                       
      implicit double precision (A-H,O-Z)                                       
c     adjusts keogh deductions to requested year levels                         
      dimension data(255),comnew(255)                                           
      double precision keogh, kghmax,kghlim                                     
      kghmax = 7500.                                                            
      if (lawyr.eq.1982.or.lawyr.eq.1983) kghmax = 15000.                       
      if (lawyr.ge.1984) kghmax = 30000.                                        
      bus = data(17)+data(75)+data(79)-data(80)                                 
      retlim = max(0.0d0,.15*bus)                                               
      kghlim = min(retlim,kghmax)                                               
      keogh = min(data(28),kghlim)                                              
      keoles=max(0.0d0,comnew(14)-keogh)                                        
      return                                                                    
      end                                                                       
c                                                                               
      double precision function irales(data,comnew,lawyr)                       
      implicit double precision (A-H,O-Z)                                       
c     adjusts ira deductions tp requested year levels                           
      dimension data(255),comnew(255)                                           
      double precision iramax, iralim, ira                                           
      integer sep                                                               
      mst = int(data(2))                                                             
      sep = 1                                                                   
      if(mst.eq.3.or.mst.eq.6) sep = 2                                          
      iramax = 3000.d0/sep                                                      
      if (lawyr.ge.1981) iramax = 4000.d0/sep                                   
      if(mst.eq.1.or.mst.eq.4.or.mst.eq.7)iramax = iramax/2.                    
      bus = data(17)+data(75)+data(79)-data(80)                                 
      busnet = max(0.0d0,bus-comnew(14))                                        
      iralim = min(data(11)+busnet,iramax)                                      
      ira = min(data(29),iralim)                                                
      irales=max(0.0d0,comnew(12)-ira)                                          
      return                                                                    
      end                                                                       
c                                                                               
      double precision function divexc(data,comnew,law)                         
      implicit double precision (A-H,O-Z)                                       
c     computes the amount of the federal div (int) excl                         
      dimension data(255), comnew(255)                                          
      divexc=0.                                                                 
      diff=0.                                                                   
      if(law.ne.1981) diff= data(12) - comnew(4)                                
      if(law.eq.1981) diff= data(12) + data(14) - comnew(4)                     
      divexc=diff                                                               
      return                                                                    
      end                                                                       
c                                                                               
      double precision function disab(data,comnew,law)                          
      implicit double precision (A-H,O-Z)                                       
c     computes amount of federal disability exclusion                           
      dimension data(255),comnew(255)                                           
      disab=0.                                                                  
      if(law.ge.1981.and.law.le.1985) then                                      
           disab=data(25)                                                       
        else                                                                    
           disab=max(0.0d0,data(25)-comnew(16))                                 
      endif                                                                     
      return                                                                    
      end                                                                       
c                                                                               
c                                                                               
c MI-1040CR and NY IT-214 use qualifying homestead taxes
c even when the federal return takes the standard deduction.
      double precision function d51()
      implicit double precision (A-H,O-Z)
      common/data51/paid
      d51=paid
      return
      end

      double precision function renter(data,comnew)                             
      implicit double precision (A-H,O-Z)                                       
c     determines whether a return with no property tax is likely to             
c     pay rent                                                                  
      common/calc/hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,
     &earncr,credit,rt,taxbc,rebate,solcrd,ctc,gcred,amt,fedtax,
     &rcred,refcrd,taxinh,taxinw,stath,statw
      common/data51/d51
      dimension data(255), comnew(255)                                          
      renter=0.                                                                 
c      agi=max(0.0d0,comnew(2))                                                 
      y=data(11)+data(23)                                                       
      y=y+comnew(84)                                                            
c CA Form 540 tests the homeowners' exemption separately.
c The CSV has no exemption flag. Using property tax as a proxy
c excludes eligible tenants who paid possessory interest tax.
      if(d51.lt.1.and.data(160).gt.0.) renter=1.
      return                  
      end

      double precision function xjobs(data,law)
      implicit double precision (A-H,O-Z)
      dimension data(255),rate1(1977:1994),rate2(1977:1994)
      data rate1/10*.5d0,3*.4d0,5*0.0d0/
      data rate2/10*.25d0,8*0.0d0/
      amt1=0.
      amt2=0.
      xjobs=0.
      if(law.le.1986) then
          amt1=data(37)*2/3
          amt2=amt1/2
          xjobs=min(12000.0d0,(amt1/rate1(law))+(amt2/rate2(law)))
      elseif(law.ge.1987.and.law.le.1989) then
          amt1=data(37)
          amt2=0.
          xjobs=min(6000.0d0,(amt1/rate1(law)))
      elseif(law.ge.1990) then
          xjobs=0.
      endif
      return
      end
