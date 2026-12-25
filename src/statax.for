
      subroutine statax(d,lawyr,c)
c subroutine calls appropirate state routine based on d(6)                                      
      implicit double precision (A-H,O-Z)                                       
      parameter(lastat=2025,last=2026)                                                    
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,              
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)                      
      common/calc/s(25)
      common/data51/d51
      common/kept49/paybase(9)
      common/cficachg/foasdi,femtx
      dimension pay(255)
      dimension d(255),c(255)                                           
      dimension ds(255),coms(255)                                               
c DO NOT FORGET TO UPDATE parameter(lastat) EVERY YEAR                     

      s=0
      s(1)=d(159)
      s(2)=d(160)
      c(74)=0.                                                             
      id=int(abs(d(6))) 
      if(id.le.0.or.id.gt.51) return                                            

      if(lawyr.lt.1977) then                                                    
        write(*,*) 
     &  'TAXSIM: State Tax Calculator available for years 1977+',
     & int(d(100)),lawyr              
        stop 77                                                                   
      endif                                                                     

      flate = 1.                                                                
      law = lawyr                                                               
      if(int(extnd(21)).gt.1) law = int(extnd(21))

      if(lawyr.gt.lastat) then 
         flate = xndxa(law)/xndxa(lastat)                                        
         law = lastat                                                            
      else
         flate=1d0
         law=lawyr
      endif
                                                                                  
c State credits use property tax in the same year's dollars as
c income and rent, even on the federal standard deduction trial.
      saved51=d51
      ds=d
c keptpay gives these to a state's own federal pass.
      paybase=d([11,17,85,86,211,212,214,215,216])
      call omit49(ds)
      s(1)=ds(159)
      s(2)=ds(160)
      coms=c
c The federal pass kept omitted earnings for payroll tax. Credits
c and limits that depend on earnings must not count them. Michigan
c reads them only to check the deduction for half of SE tax.
      if(id.ne.23.and.
     &   any(int(extnd(49)).eq.[11,17,211,212,214,215])) then
         pay=c
         soasdi=foasdi
         semtx=femtx
         call sstax(ds,pay,int(d(101)))
         foasdi=soasdi
         femtx=semtx
         coms(205:206)=pay(205:206)
         coms(211:212)=pay(211:212)
      endif
      if(id.eq.50) call wischedi(ds,coms)
      if(lawyr.gt.lastat) then 
         d51=d51/flate
         do i=11,99                                                            
            ds(i) = ds(i)/flate
            ds(i+100) = ds(i+100)/flate
         enddo
c Keep business income and the spouse share of d(17) together.
c GA, ME, MD and MI convert these inputs in their worksheets.
         if(.not.any(id.eq.[11,20,21,23])) then
            ds(211:216)=ds(211:216)/flate
            ds(224)=ds(224)/flate
         endif
         coms=coms/flate
c Keep the itemizer flag, exemption count (68), child counts,
c and supplied-benefits flag intact. Maine scales 65 itself.
         coms([26,65,68,227])=c([26,65,68,227])
         coms(248:250)=c(248:250)
c Federal rates and phaseout flags in /newshr/. State routines
c already undo the scaling of the AGI slope in 91.
         coms([9,66,72,73])=c([9,66,72,73])
         coms(99:136)=c(99:136)
c The federal routines reuse some of these slots for dollars.
         if(d(101).lt.1987d0) then
            coms(137:142)=c(137:142)
            coms(145)=c(145)
         else
            coms(143:146)=c(143:146)
            coms(160)=c(160)
            coms(164:167)=c(164:167)
            coms([185,187,192,193,207])=c([185,187,192,193,207])
         endif
      endif

c change law to lawyr for updated states
      select case(id)
      case(1)                                                                                
      call altax(ds,coms,stax,law)                                              
      case(2)                                                                  
      call aktax(ds,coms,stax,law)                                              
      case(3)                                                                  
      call aztax(ds,coms,stax,law)                                              
      case(4)
      call artax(ds,coms,stax,law)                                              
      case(5)
      call catax(ds,coms,stax,law)           
      case(6)
      call cotax(ds,coms,stax,law)
      case(7)
      call cttax(ds,coms,stax,law)                                              
      case(8)
      call detax(ds,coms,stax,law)                                              
      case(9)
      call dctax(ds,coms,stax,law)                                              
      case(10)
      call fltax(ds,coms,stax,law)
      case(11)
      call gatax(ds,coms,stax,law,lawyr,flate)
      case(12)
      call hitax(ds,coms,stax,law)                                              
      case(13)
      call idtax(ds,coms,stax,law)                                              
      case(14)
      call iltax(ds,coms,stax,law)                                              
      case(15)
      call intax(ds,coms,stax,law)                                              
      case(16)
      call iatax(ds,coms,stax,law)                                              
      case(17)
      call kstax(ds,coms,stax,law)                                              
      case(18)
      call kytax(ds,coms,stax,law)                                              
      case(19)
      call latax(ds,coms,stax,law)                                              
      case(20)
      call metax(ds,coms,stax,law,flate)
      case(21)
      call mdtax(ds,coms,stax,law)                                              
      case(22)
      call matax(ds,coms,stax,law)                                              
      case(23)
      call mitax(ds,coms,stax,law)                                              
      case(24)
      call mntax(ds,coms,stax,law)                                              
      case(25)
      call mstax(ds,coms,stax,law)                                              
      case(26)
      call motax(ds,coms,stax,law)                                              
      case(27)
      call mttax(ds,coms,stax,law)                                              
      case(28)
      call netax(ds,coms,stax,law)                                              
      case(30)
      call nhtax(ds,coms,stax,law)                                              
      case(31)
      call njtax(ds,coms,stax,law)                                              
      case(32)
      call nmtax(ds,coms,stax,law)                                              
      case(33)
      call nytax(ds,coms,stax,law)                                              
      case(34)
      call nctax(ds,coms,stax,law)                                              
      case(35)
      call ndtax(ds,coms,stax,law)                                              
      case(36)
      call ohtax(ds,coms,stax,law)                                              
      case(37)
      call oktax(ds,coms,stax,law)                                              
      case(38)
      call ortax(ds,coms,stax,law)                                              
      case(39)
      call patax(ds,coms,stax,law)                                              
      case(40)
      call ritax(ds,coms,stax,law)                                              
      case(41)
      call sctax(ds,coms,stax,law)                                              
      case(43)
      call tntax(ds,coms,stax,law)                                              
      case(45)
      call uttax(ds,coms,stax,law)                                              
      case(46)
      call vttax(ds,coms,stax,law)                                              
      case(47)
      call vatax(ds,coms,stax,law,lawyr)
      if(lawyr.le.lastat) c=coms
      case(48)
      call watax(ds,coms,stax,law)
      case(49)
      call wvtax(ds,coms,stax,law,flate)
      case(50)
      call witax(ds,coms,stax,law)
      case default
      stax=0.d0
      end select
      d51=saved51
      c(74) = stax*flate
      bracket=s(12)
      do i=1,25
         s(i)=s(i)*flate
      enddo    
c The bracket rate is a percentage, not dollars. The other states
c still need checking.
      if(id.eq.27) s(12)=bracket
      return                                                                    
      end                                                                       
