
      subroutine check(lawyr,idtl,mtr,x,nx,data,vars,ifipsoi)
      implicit double precision(a-h,o-z)
c Last law year that TAXSIM accepts. PolicyEngine covers later years
c (PolicyEngine/taxsim#46). The cccage/ctcage/eicage arrays in
c taxsim.for end at 2025, so later years must not reach them.
      parameter(last=2025)
      dimension x(nx),data(255)
      character(len=20) states(0:55)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      common/parms/exist,uparms
      character(len=8) mslab(0:8)
      logical in,exist
      dimension idtla(0:7)
      character(len=1024) uparms
      data idtla/1,0,1,1,1,1,0,0/
      common/ifip/ifip2irs(0:56)
      common/nrecc/nrec
      common/cstates/states
      common/comexe/isexe,agevars,depvars,ispuf
      logical isexe,agevars,depvars,ispuf
      logical has6,has13,has17,has18
      common/depcols/has6,has13,has17,has18
      character(len=16) vars(2,nx)
      character(len=10) cdatev
      integer depidx(4)
      data depidx/37,8,9,10/
      data mslab/' ','Single','Married',' ','HoH',' ',
     &           'Separate',2*' '/
      if(idtl.eq.5) then
        if(data(100).lt.0)write(*,6)(x(i),i=1,nx)
6       format(100(10f8.0/))
        call cdates(cdatev)
        write(*,*)
     & "NBER TAXSIM @(#) $Version of: " , cdatev,' With TCJA',
     & ' and BBB.'
        
c        if(uparms(9:9).ne."/") then 
c           write(*,'(a)')'User modifications to tax law'
c           write(*,'(a)') trim(uparms)
c           if(exist.and.uparms.eq." ") write(*,'(a)')
c     & 'were read from taxsim.nml.'
c        endif
        write(*,*)'State law coded through 2025.'
        write(*,*)'Later state laws extrapolated from that year.'
         iext1 = int(x(4))
        if(mtr.eq.85) then
          write(*,*) 'Marginal tax rate wrt taxpayer earnings.'
        elseif(mtr.eq.11) then
          write(*,*) 'Marginal tax rate wrt combined wages.'
        elseif(mtr.eq.17) then
          write(*,*) 'Marginal tax rate wrt self-employment income.'
        elseif(mtr.eq.86) then
          write(*,*) 'Marginal tax rate wrt spouse earning.'
        elseif(mtr.eq.70) then
          write(*,*) 'Marginal rate wrt long-term gains.'
        elseif(mtr.eq.56) then
          write(*,*) 'Marginal rate wrt Mortgage Interest Paid.'
        else
          write(*,*) 'Marginal rate for mtr code',mtr
        endif
      endif

      ierr=0
      lawyr=int(data(101))
      if(idtl.ne.0.and.idtl.ne.2.and.idtl.ne.5) then 
         write(*,*) 'TAXSIM: Debug Flag out of bounds   : ',idtl
         write(*,*) 'TAXSIM: idtl should be 0,2, or 5 only.'
         ierr=1
      endif
      
      if((mtr.lt.11.or.mtr.gt.99).and.mtr.ne.0.d0) then
         write(*,*) 'TAXSIM: Request for marginal rate on a code'
            ierr=2
      endif
      
      if(int(abs(data(2))).ge.7.or.int(abs(data(2))).eq.5) then 
         write(*,*) 'TAXSIM: Bad value for mstat',data(2)
         ierr=3
      endif
c Bound dep6, dep13, dep17 and dep18 by depx in every year, before
c comparing age bands. Omitted CSV fields are zero.
      if(depvars) then
         do j=1,4
            i=depidx(j)
            if(x(i).gt.x(7)) then
               write(*,*) 'TAXSIM: ',trim(vars(1,i)),
     &            ' exceeds depx:',x(i),x(7)
               ierr=7
            endif
         enddo
      elseif(data(203).gt.data(8)) then
         write(*,*) 'TAXSIM: More EIC eligible than depx value ',
     & int(data(203)),int(data(8))
         write(*,*) 'TAXSIM: Compare depx, or dep17, dep18 '
     &    ,'to age1..age9 variables.'
         ierr=7
      endif
      if(ierr.eq.0.and.lawyr.ge.1998.and.lawyr.le.last) then
c Compare against the next supplied wider count. An omitted column
c cannot impose a zero limit on a narrower one.
         eiclim=data(203)
         ctclim=data(208)
         if(depvars) then
            if(.not.has18) eiclim=data(8)
            if(.not.has17) ctclim=eiclim
         endif
         if(lawyr.ne.2021.and.data(207).gt.ctclim) then
            write(*,*) 'TAXSIM: More CCC elegible than CTC elegible'
     &     ,data(207),ctclim,lawyr
         write(*,*) 'TAXSIM: Compare depx, or dep17, dep18 '
     &    ,'to age1..age9 variables.' 
            ierr=5
         endif

         if(data(208).gt.eiclim) then
            write(*,*) 'TAXSIM: More CTC elegible than EIC elegible'
     &     ,data(208),eiclim
         write(*,*) 'TAXSIM: Compare depx, or dep17, dep18 '
     &    ,'to age1..age9 variables.' 
           ierr=6
         endif
      endif

      if(data(8).gt.15.or.data(208).gt.25) then
         write(*,*) 'TAXSIM: More than 25 dependents:',data(8)
         ierr=8
      endif
c this is wrong - a parent might be  a dependent
c      if(agevars.and.data(8).gt.0d0) then
c         do ii=43,42+int(data(8))
c            if(data(200+ii).le.0d0) then
c               write(*,*)"TAXSIM: An ageN variable is zero:"
c               write(*,*)"TAXSIM: Use 1 for infants."
c               write(*,'(1x,a11,i0)')"TAXSIM: age",ii-42
c               write(*,*)'TAXSIM: Do not specify depNN and ageN.'
c               write(*,*)'TAXSIM: If ageN is a column in the csv'
c               write(*,*)'TAXSIM: file, then depx columns must be'
c               write(*,*)'TAXSIM: non-zero.'
c               ierr= 43
c            endif
c         enddo
c      endif
      isumdeps=0
      do 100 ii=43,52
         if(x(ii).gt.0) isumdeps=isumdeps+1
         if(x(ii).lt.0..or.x(ii).gt.114) then 
           write(*,*) 'TAXSIM: Improbable dependent age: ',
     &     'age',ii-42,'=',sngl(x(ii)),'not in 0-114.'
           ierr=42
         endif
100   continue
      if(isumdeps.gt.int(data(8))) then 
         write(*,*)'TAXSIM: More ageN values(',isumdeps,
     & ') specified than depx(',int(data(8)),') value.'
         ierr=42 
      endif

      if(data(8).ne.int(data(8))) then
         write(*,*) 'TAXSIM: depx must be an integer:',data(8)
         ierr=9
      endif
      
      if(x(5).lt.0.or.x(5).gt.114) then
         write(*,*) 'TAXSIM: Unbelievable primary age:',x(5)
         ierr=10
      endif

      if(x(6).lt.0.or.x(6).gt.114) then
         write(*,*) 'TAXSIM: Unbelievable spouse age:',x(6)
         ierr=11
      endif

      if(x(3).ne.int(x(3)).or.x(55).ne.int(x(55))) then
         write(*,*) 'TAXSIM: State code must be integer.',x(3),
     & x(55)
         ierr=13
      endif

      if(x(2).lt.1960d0.or.x(2).gt.last) then
          write(*,*) 'TAXSIM: Federal tax calculator available', 
     & ' 1960 - ',last,' only.'
          ierr=14
      endif

      if(x(2).ne.int(x(2))) then
          write(*,*) 'TAXSIM: Tax law year must be integer.',x(2)
          ierr=15
      endif

c Codes 1-56 map to SOI codes, with 0 for unassigned codes. IPUMS
c codes 57-86 (state groups, Puerto Rico) name no single state, so
c they leave the state unspecified. An error stops the whole run.
      ifipsoi = 0
      if(in(int(x(55)),1,56)) ifipsoi = ifip2irs(int(x(55)))
      if(x(3).eq.0.and.(x(55).lt.0.or.x(55).gt.86)) then
         write(*,*) 'TAXSIM: ',x(55),' is not a valid FIPS state code'
         write(*,*)'TAXSIM:',
     &     'https://usa.ipums.org/usa-action/variables/STATEFIP'
         ierr=20
      elseif(in(int(x(55)),1,56).and.x(3).ne.0.and.
     &       x(3).ne.ifipsoi) then
         write(*,*) 'TAXSIM: State and statefip disagree.',x(3),x(55)
         ierr=21
      endif

c The state loop has not set data(6) yet. Check this row's SOI
c request (including -1 for all states) or state FIPS code.
      if(lawyr.lt.1977.and.
     &   (x(3).ne.0.or.in(int(x(55)),1,56))) then
         write(*,*) 'TAXSIM: State tax calculator available 1977+ only'
         ierr=16
      endif
      
      if(x(3).lt.-1.or.x(3).gt.51) then
          write(*,*) 'TAXSIM: ',x(3),' is not a valid SOI state code'
          write(*,*) 'TAXSIM: See http://taxsim.nber.org/statesoi.html'
          ierr=18
      endif

      if(x(4).ne.2d0) then 
c Test each amount so a wage or business loss cannot offset income.
        if(x(12).ne.0d0.or.x(54).ne.0d0.or.x(31).ne.0d0.or.
     &     x(32).ne.0d0.or.x(36).ne.0d0) then
           write(*,*) 'TAXSIM: Secondary wage ',x(12)
           write(*,*) 'TAXSIM: Secondary SE '  ,x(54)
           write(*,*) 'TAXSIM: Secondary QBI,SSBI ',x(31),x(32)
           write(*,*) 'TAXSIM: Secondary UI',x(36)
           write(*,*) 'TAXSIM: Non-joint return with spousal income'
           write(*,*) 'TAXSIM: Separate filers report only own income'
           ierr=22
        endif
      endif
      if(x(4).ne.2.d0.and.x(6).gt.0d0) then
         write(*,*) 'TAXSIM: Non-joint return with non-zero sage'
         write(*,*) 'TAXSIM: Ages ',x(6)
         ierr=23
      endif

      if(idtl.eq.0.or.idtl.ge.2.and.idtl.le.12) then
          continue
      else
          write(*,*)'TAXSIM: idtl=',idtl, 'is not one of 0,2-6'
          ierr=24
      endif
c Match the subscript guard in taxsim before truncating to an integer.
      do ii=39,41,2
         if(x(ii).gt.ubound(extnd,1).or.x(ii).ne.dnint(x(ii))) then
            write(*,*) 'TAXSIM: Unsupported option ',trim(vars(1,ii)),
     &                 ' = ',x(ii)
            ierr=25
         elseif(x(ii).eq.49.and.x(ii+1).ne.0) then
            write(*,*) 'TAXSIM: Option 49 was removed. Set the input ',
     &                 'to zero instead.'
            ierr=25
         elseif(x(ii).eq.79.and.x(ii+1).ne.0) then
            write(*,*) 'TAXSIM: Option 79 was removed. The last ',
     &                 'release that has it is v2026.12.08.'
            ierr=25
         endif
      enddo
      if(ierr.eq.25) goto 17
      do 10 i=4,nx
         if(x(i).lt.0.and.vars(2,i).eq."P") then
            ierr=-1
            goto 17
         endif
10    continue
17    continue
      if(ierr.eq.-1) then
c9     write(*,*) 'TAXSIM: Disallowed negative value:', x(i)            
      write(*,*) 'TAXSIM: Item in error            :',i,vars(1,i),x(i)
      endif
      if(ierr.ne.0) then
c8     write(*,*) 'TAXSIM: Record ID                :',int(x(1))
      write(*,*) 'TAXSIM: Logical Record Number    :',nrec
      write(*,*) 'TAXSIM: Law Year                 :',int(x(2))
      write(*,*) 'TAXSIM: State id (SOI/FIPS)      :',int(x(3)),
     &  int(x(55))
      write(*,*) 'TAXSIM: Data record, as converted:'
      do ii=1,nx,4
         j=3
         if(ii+3.gt.nx) j=nx-(ii)
         write(*,'(a8,1x,4(a9,i6,1x))')' TAXSIM:',
     &  (vars(1,ii+jj),int(x(ii+jj)),jj=0,j)
      enddo
      write(*,*) 'TAXSIM: Abandoning processing    :',ierr      
      write(*,*) 'TAXSIM: Taxsimtest version of    : 2026120313'
      endif
      if(idtl.eq.5) then 
        write(*,*)
        write(*,*) 'Input Data:                   '
        write(*,3) ' 1. Record ID:             ',  x(1)
        write(*,2) ' 2. Tax Year:              ',  x(2)
        if(x(3).gt.0) then
          write(*,4) ' 3. State (SOI code):         ',int(x(3)),
     &    states(min(55,int(x(3))))
        elseif(x(55).gt.0.) then
          write(*,4) ' 3. State (FIPS code):        ',int(x(55)),
     &    states(ifipsoi)
        else
          write(*,4) ' 3. State not specified'
        endif
        ms = int(data(2))
        write(*,1) ' 4. Marital Status:        ',  x(4),mslab(ms)
        write(*,2) ' 5. Age (Txpyr/Spouse):    ',  x(5),x(6)
        write(*,2) ' 6. Dependent Exemptions:  ',  x(7)
c Only age1 through age10 exist, even when dep13 is larger.
        nages=int(min(x(8),10d0))
        write(*,7) ' 7. Dependent Ages         ',
     &     (int(x(ii)),ii=43,42+nages)
        write(*,7) '    Birth years            ',
     &     (int(x(2)-x(ii)),ii=43,42+nages)
        write(*,7) ' 8. #deps for CCC/CTC/EIC: ',  int(data(207)),
     &     int(data(208)),int(data(203))
        write(*,2) ' 9. Wages (Txpyr/Spouse):  ',  x(11),x(12)
        write(*,2) '10.Self-employment income: ',  x(53),x(54)
        if(extnd(89).gt.0) write(*,*) 'Not including business income'
        write(*,2) '11. Dividend Income:       ',  x(13)
        write(*,2) '12. Interest Received:     ',  x(14)
        write(*,2) '13. Short Term Gains:      ',  x(15)
        write(*,2) '14. Long Term Gains:       ',  x(16)
        write(*,2) '15. Other Property:        ',  x(17)
        write(*,2) '16. Other Non-Property:    ',  x(18)
        write(*,2) '17. Taxable Pensions:      ',  x(19)
        write(*,2) '18. Gross Social Security: ',  x(20)
        write(*,2) '19. Txpy/Spouse UI:        ',  x(35),x(36)
        write(*,2) '20. Non-taxable Transfers: ',  x(22)
        write(*,2) '21. Rent Paid:             ',  x(23)
        write(*,2) '22. Property Taxes Paid:   ',  x(24)
        write(*,2) '23. Other Itemized Deds:   ',  x(25)
        write(*,2) '24. Child Care Expenses:   ',  x(26)
        write(*,2) '25. Mortgage Interest:     ',  x(27)
        write(*,2) '26. S-Corp profits:        ',  x(28)
        write(*,2) '27. Txpy/Spouse QBI w/o PO:',  x(29),x(31)
        write(*,2) '28. Txpy/Spouse SSTB w PO: ',  x(30),x(32)
        if(x(40).gt.0) write(*,2) 
     &    '29. opt1/value:              ',x(39),x(40)
        if(x(42).gt.0) write(*,2) 
     &    '30. opt2/value:              ',x(41),x(42)
        if(x(56).ne.0) write(*,2)
     &    '31. Cash gifts (charcash): ',x(56)
        if(x(57).ne.0) write(*,2)
     &    '32. Property (charprop):   ',x(57)
      endif
      if(ierr.ne.0) stop 1
      return
1     format(a31,f11.2,1x,a8)
2     format(    a31,4f11.2 )
3     format(    a31,2f13.0 )
4     format(    a31,i8,'   ',a16)
5     format(    a31,5x,10f5.1)
7     format(    a31,5x,10i5)
      end
