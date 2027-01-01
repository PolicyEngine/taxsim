

        program taxsim
compilation date 2026120313
      parameter(last=2025,las=1)
      implicit double precision(a-h,o-z)
      parameter(nx=57)
      dimension cccage(1960:last),eicage(1960:last),ctcage(1960:last)
      logical lastrec,isexe,agevars,depvars,iend,dchouse
      logical qbiout,mecared,forced
      common/meelect/xfull,xneed,melect,forced
      dimension basein(255),probe(255),stprobe(25)
      double precision itemin(255)
      logical cut
      common/linecut/cut
      integer nrow
      integer list(nx),nuse,isgn
      character(len=1024) line
cftp  character(len=64) arg
      character(len=16) vars(2,nx),dnames(nx)
      common/varsc/vars
      common/mrhc/mrh
      common/ssa/ficavars(31)
      common/state/t(25)
      common/calc/s(25)
      common /psubr/ xndx,amtpi,almnpx,egtrra,almzbr,almst,enders,
     &gjtrra,ratmul,cgmul,amtmul,tipra,wilhlc,extnd(0:100)
      double precision run_extnd(0:100)
      common/fsrates/ficar,frate,srate
      common/cficachg/foasdi,femtx
c Preserve the actual trial increment separately from the sum.
      common/mtrstep/fdiff,mtr
      logical claimedqc,qcbase,qcheld,qcans
      common/qcheldc/qcheld,qcans
      common/qcbasec/qcbase
      common/comexe/isexe,agevars,depvars,ispuf
      logical has6,has13,has17,has18
      common/depcols/has6,has13,has17,has18
      common/nrecc/nrec
      common/notpufc/notpuf
      common/newshr/comnew(255)
      common/comold/d(255)
      common/dindiv/data(255)
      common/data51/d51
      common/xcom/x(55)
      common/oneage/lone
      double precision csvrow(nx+1)
      double precision childage(43:52),filerage
      data cccage/4*12.,8*12.,17*14.,36*12.,las*12/
      data eicage/15*100.,50*18.,las*18/
      data ctcage/38*0.,23*17.,18.,3*17.,las*17/
      data lastrec,iend/2*.false./
c A few lost bits can hide a half cent in the CSV. Limit the
c allowance when large gains and losses cancel in the return.
      orprint(y)=min(rndhi(y),y+2d0*epsilon(y)*abs(y))
c 5 page 9 dep17 13 dividends 17 otherprop 21 ui 25 otheritem
c 29 pbusinc 33 idtl 37 dep6 41 opt2 45 age2 49 age7 53 psemp

cftp  call getarg(1,arg)
cftp  if(arg.ne.'') open(5,file=arg)
      nrec = 0
      nrow = 0
      notpuf=1
      if(isexe) then
c      do 1 i=0,100
c         extnd(i) = 0.
c1     continue
c      do 2 i=1,255
c        d(i) =0.d0
c        data(i) = 0.d0
c        comnew(i) = 0.d0
c2     continue 
      d=0
      c=0
      data=0
      extnd=0
      foasdi=0d0
      femtx=0d0
      else
      endif
      data(3) = 1.d0
      data(96) = -1.d0
      if(isexe) then
         call begin(line,list,nuse,nx,vars,dnames)
c Use the parsed CSV header for the whole run, including rows with
c explicit zeros. HTTP GET names only the counts of dependents.
         has6  = any(dnames(:nuse).eq.'dep6')
         has13 = any(dnames(:nuse).eq.'dep13')
         has17 = any(dnames(:nuse).eq.'dep17')
         has18 = any(dnames(:nuse).eq.'dep18')
      endif
      if(agevars.and.depvars) then 
         write(*,*)'TAXSIM: Do not specify age1... and depNN'
         write(*,*)'variables in the same Taxsim input csv'
         write(*,*)'file. They are alternatives.'
         stop
      endif
c      call getparm
      run_extnd = extnd
100   continue
c If data is http web form, skip reading values
c      if(x(1).lt.0)then
c          write(*,*) 'Input line (131 chars):' 
c          write(*,*) line(1:131)
c          write(*,*) 'Becomes:'
c          write(*,*) (i,' ',vars(1,i),"=",int(x(i)),i=1,nx)
c      endif
      if(list(1).gt.0.and.isexe) then
        call getline(line,iend)
        if(iend) goto 999
        nrow=nrow+1
        if(cut) then
           write(*,'(a,i0,a)') ' TAXSIM: ERROR Data row ',nrow,
     &        ' is over 1024 characters.'
           stop 901
        endif
        csvrow=0d0
        read(line,*,end=998,err=993) (csvrow(list(i)),i=1,nuse)
c Keep the original 55 inputs in /xcom/ for state routines.
        x=csvrow(1:55)
      else
c The HTTP namelist populates /xcom/ directly.
        csvrow=0d0
        csvrow(1:55)=x
      endif
      data(255) = 1.
      data(100) = x(1)
      data(70) = 0.d0
      data(101) = x(2)
      lawyr = int(data(101))
      data(103) = x(2)
      data(3) = 1.d0
      data(7) = 1.d0
      data(8) = x(7)
      data(105) = 0.
      if(x(4).eq.1.or.x(4).eq.3) then
c Head of Household is determined way below.
        if(x(7).eq.0) then 
           data(2) = 1.d0
        else
           data(2) = 1.d0
        endif
      elseif(x(4).eq.2) then 
         data(2) = 2.d0
         data(7) = 2.d0
      elseif(x(4).eq.33) then
         data(2) = 1.d0
      elseif(x(4).eq.66.or.x(4).eq.6) then 
         data(2) = 6.d0
         data(3) = 2.d0
      elseif(x(4).eq.8) then
         data(2) = 1.d0
         data(7) = 0.d0
         data(105) = 1.d0
      elseif(x(4).eq.0) then
         data(2) = 0.
      elseif(x(4).eq.5) then 
         data(2) = 5.
      else
         write(*,*) 'Bad mstat',x(4),"x=",x
         stop 4
      endif
c If a joint return gives one age, both spouses count as that old.
c The couple's pension stays with the spouse whose age is given.
      lone=0
      if(x(4).eq.2) then
         if(x(5).gt.0.and.x(6).le.0) lone=1
         if(x(6).gt.0.and.x(5).le.0) lone=2
         if(x(5).le.0) x(5)=x(6)
         if(x(6).le.0) x(6)=x(5)
      endif
      data(9) = 0.
      if(x(5).ge.65) data(9) = 1.d0
      if(x(6).ge.65) data(9) = data(9) + 1.d0
      do ii=203,209
         data(ii)=0.d0
      enddo
c      data(205) = max(x(5),x(6))
c      if(int(data(205)).eq.0) then 
c         if(int(data(5)).eq.8) then 
c            data(205)=14d0
c         else
c            data(205)=40d0
c         endif
c      endif
c      data(206) = min(x(5),x(6))
      data(205)=x(5)
      data(206)=x(6)
      if(int(data(2)).eq.2.and.int(data(206)).eq.0) data(206)=40d0
      data(17) = 0.d0
      data(85) = x(11)
      data(86) = x(12)
      data(11)  = data(85) + data(86)
      data(17)  = x(53)+x(54)
      data(216) = x(54)
      data(12) = 0.d0
      data(24) = 0.d0
      data(200) = 1.d0
      data(201) = 0.d0
      if(data(11).ne.0) then 
        data(201)=data(86)/data(11)
        data(200) = x(7)/data(11)
      endif
      data(12)  = x(13) + .001d0
c Keep the offset in gross dividends. From 2003 slot 176 holds
c only the qualified dividends supplied by the filer.
      data(176) = data(12)
      if(lawyr.ge.2003) data(176) = x(13)
      data(14)  = x(14)
      data(68)  = x(15)
      data(70)  = x(16)
      data(79)  = x(17)
      data(21)  = x(18) 
      data(20)  = x(19)
      data(91)  = x(20)
      data(180) = x(36)
      data(82) = max(x(21),x(35)+x(36))
      data(41)  = x(22)
      data(160) = x(23)
      data(51)  = x(24)
      d51=data(51)
      data(66)  = x(25)
      data(58:59) = csvrow(56:57)
      data(64)  = x(26)
      data(56)  = x(27)
      data(210) = x(37)
c For EIC, section 152(c)(3) requires a child to be younger than
c either joint filer from 2009. Zero denotes an unknown filer age.
      data(225)=0d0
      if(agevars) then
c Bound the table index only. check still rejects the original year.
         iageyr=max(1960,min(last,lawyr))
         childage=x(43:52)
c IRC 152(c)(3) from 2009: younger than either joint filer.
c Skip the test if either required age is missing. On a joint return
c with one age the other was filled in above.
         if(lawyr.ge.2009.and.x(5).gt.0.and.
     &      (x(4).ne.2.or.x(6).gt.0)) then
            filerage=x(5)
            if(x(4).eq.2) filerage=max(filerage,x(6))
c Use the first adult age for child counts. Keep older ages for
c state tests such as Kentucky's under-24 family size.
            where(childage.ge.filerage) childage=max(19d0,childage)
         endif
         do 6 ii=43,52
            data(200+ii)=x(ii)
            age=childage(ii)
            if(age.gt.0) then
c Care and EIC ages include the full year before the next birthday.
              if(age.lt.6.d0) data(210)=data(210)+1.d0
              if(age.lt.cccage(iageyr)+1.d0) data(207)=data(207)+1.d0
              if(age.lt.eicage(iageyr)+1.d0) then
                 data(203)=data(203)+1.d0
                 data(225)=data(225)+1.d0
              else
                 data(209)=data(209)+1.d0
              endif
              if(age.lt.ctcage(iageyr)) data(208)=data(208)+1.d0
            endif
6        continue
      elseif(depvars) then
c drf april 2024
         data(207) = x(8)
         data(208) = x(9)
         data(203) = x(10) 
c Without dep18 the next wider count is depx, as in numlt.
         if(.not.has18) data(203) = data(8)
         data(209) = data(8)-data(203)
         data(210) = x(37)
      else
c         if(x(26).gt.0d0) then 
            data(207)=data(8)
c         else
c            data(207)=0d0
c         endif
         data(203)=data(8)
         data(208)=data(8)
c drf april 2024
c         data(210)=x(37)
c drf nov 2025
          data(210)=0
c Only age1 through age10 have slots, even when depx is larger.
c Clear them first, or a larger family's children stay for later rows.
          data(243:252)=0d0
          do ii=43,42+int(min(data(8),10d0))
             data(200+ii)=10
          enddo
      endif
      if(.not.agevars) data(225)=numlt(19,data)

c A married filer considered unmarried (7703(b)) supplies mstat=1.
c Keep the existing surviving-spouse conversion before check.
c Only input 6 with dependents changes. Where old separate-return
c rules differ, keep childless calculations compatible (issue 145).
      if(int(data(7)).eq.1.and.data(8).gt.0.and.x(4).ne.6)
     &   data(2)=4d0
      data(213) = x(28)
      data(211) = x(29)
      data(212) = x(30)
      data(214) = x(31)
      data(215) = x(32)
c Restore run defaults before applying this row's options, including
c any settings that option 30 changed on the preceding row.
      extnd = run_extnd
      do ii=39,41,2
         if(x(ii).gt.0d0.and.x(ii).le.ubound(extnd,1)
     &      .and.x(ii).eq.dnint(x(ii)))
     &      extnd(int(x(ii)))=x(ii+1)
      enddo
c uncomment this for production, include for mrh testing
      mrh=0
c set up for comparison to PSL or TaxAct
      if(int(extnd(30)).ge.1) then 
c In 2020 Form 1040 line 10b lowers AGI only on the standard
c return. Option 30 overrides option 51 to compare both taxes.
c In 2021 law87 already counts line 12b with the standard amount.
         if(lawyr.eq.2020.and.data(58).gt.0d0) then
            extnd(51)=0d0
         else
            extnd(51)=3d0
         endif
         extnd(53)=3d0
         extnd(54)=0
         extnd(88)=1d0
         extnd(27)=1d0
         extnd(91)=1d0
         mrh=1
      else
         extnd(54)=1
      endif
c      if(extnd(51).eq.3) data(4)=-3d0
c Option 89 uses rentpaid for professional income. Keep pbusinc
c in x(29) and otherprop in x(17). Consume the option here so
c tax routines see ordinary inputs and skip legacy adjustments
c for business income once duplicated in Schedule E.
      qbiout = extnd(89).gt.0d0
      if(qbiout) then
        data(212) = x(23)
        data(160) = 0.d0
        extnd(89) = 0.d0
      endif
      idtl = int(x(33))
c Each row without mtr gets the default, 85 (wages)
      mtr = 85
      if(x(34).ne.0) mtr = int(x(34))
      data(159) = hhincome(data)
      call check(lawyr,idtl,mtr,csvrow,nx,data,vars,ifipsoi)
c Validate and report the original ages first. numlt reads /xcom/
c directly for EIC eligibility and limits, including mixed ages.
      if(agevars) x(43:52)=childage

c The preliminary federal result stands when tcalc skips a record.
c Start without the preceding state or its tax deduction.
c The state loop below assigns the requested state from x.
      data(6) = 0.d0
      data(50) = 0.d0

c FICA tax

c      do 111 i=1,31
c        ficavars(i)=0.
c111   continue
      ficavars=0
c The return before this one ended on a marginal pass. Start afresh.
      fdiff=0d0
      call sstax(data,comnew,lawyr)
      call nlaw(data,lawyr)
      call sstax(data,comnew,lawyr)
      fica =  comnew(75)
      if(data(2).eq.0) fica = 0.d0
c -1 is a special state code meaning do all states

      if(x(3).eq.-1) then
         is=1
         if=51
      elseif(x(3).eq.-3.d0) then
         is=1
         if=10
      elseif(x(3).eq.0d0) then
         is=ifipsoi
         if=is
      else
         is=x(3)
         if=is
      endif
      diff = .01d0
      if(extnd(52).ne.0d0) diff=extnd(52)
c Pass 1 uses the requested increase for FICA in both output modes.
c Verbose income rates and detail need a final +$1 pass if different.
c Option 30 leaves only the base pass.
      npass = int(extnd(54))
      if(idtl.eq.5.and.npass.eq.1.and.diff.ne.1.d0) npass=2
      datmtr = data(mtr)
      dat176 = data(176)
      data85 = data(85)
      data86 = data(86)
      dat159 = data(159)
      data11 = data(11)
      data(93) = 1.d0
      do 11 istate=is,if
         nrec=nrec+1
         data(mtr) = datmtr
         data(11) = data85 + data86
         data(85) = data85
         data(86) = data86      
         data(159) = dat159
         data(6) = istate
         fdiff = 0.d0
         if(istate.eq.20) basein=data
         call arcalc(data,lawyr)
c Marginal passes keep this answer (see claimedqc).
         qcheld=.false.
         qcbase=claimedqc(data,comnew,1d0)
        if(data(100).lt.-2) then
            write(90,900)(data(i),i=1,220),
     &       (comnew(i),i=1,220)
900      format(22(10f12.2/)///22(10f12.2/)///)
            write(90,*)
     &'hy      rent    agi     exemp   stded   xitded  taxinc  pcred   c
     &hcr    earncr  credit  rt'
            write(90,'(a96)')
            write(90,'(12f8.0)') s
            write(90,'(27/)')
         endif
         do 8 i=1,255
            d(i) = comnew(i)
8        continue
c Through 2013 D.C. reports Schedule H household gross income.
         dchouse=istate.eq.9.and.lawyr+int(extnd(79)).le.2013
     &           .and.data(2).ne.0
         if(.not.dchouse) s(1) = dat159
         do 9 i=1,25
            t(i) = s(i)
9        continue
         fold = comnew(1)
         agiold = comnew(2)
         tiold=comnew(29)
         sold = comnew(74)
         if(qbiout) sold=comnew(181)
         boasdi = foasdi
         bemtx  = femtx
         frate = 0.
         srate = 0.
         ficar = 0.
          do 10 isgn=0,npass
           if(mtr .ne.0) then 
            fdiff = isgn*diff
            if(isgn.eq.2) fdiff = 1.d0
            data(mtr) = datmtr + fdiff
c Apply the same dividend increment to each slot's own base.
            if(mtr.eq.12) data(176) = dat176 + fdiff
            if(mtr.eq.11) then
c Only joint returns split the increase between two earners.
               if(x(4).ne.2.d0) then
                  data(85) = data85 + fdiff
                  data(86) = data86
               elseif(data11.ne.0) then
                  data(85) = data85 + fdiff*(data85/data11)
                  data(86) = data86 + fdiff*(data86/data11)
               else
                  data(85) = data85 + fdiff/2.d0
                  data(86) = data86 + fdiff/2.d0
               endif
            endif
            data(11) = data(85) + data(86)
c Apply the same income floors as on the base return, after
c updating wages. Expenses do not raise household income.
            data(159) = hhincome(data)

            call arcalc(data,lawyr)
            if(data(100).lt.-1) then
               write(*,*) 'isgn=',isgn, ' data='
               write(*,'(21(10f12.3/)//)') (data(i),i=1,220)
               write(*,*) ' comnew='
               write(*,'(21(10f12.3/)//)') (d(i),i=1,220)
               write(*,'(6f11.3)') s
            endif
            tinew=comnew(29)
            if(.not.dchouse) s(1) = data(159)
            fnew  = comnew(1)
            snew  = comnew(74)
            if(qbiout) snew=comnew(181)
c d holds the base pass. Compare unrounded payroll components.
            if(isgn.eq.1) then
               ficar=100d0*ficachange(boasdi,bemtx,d,comnew,lawyr)
     &              /fdiff
            endif
            if(isgn.eq.npass.and.fdiff.ne.0d0) then
               fbase=fold
               sbase=sold
c A change of election uses a payment in cents. Reprice only
c the itemizing endpoint with its own Schedule A payment, even
c when it is the base return. Leave the reported taxes alone.
               if(mecared(data,lawyr).and.extnd(91).le.0d0.and.
     &            d(26).ne.comnew(26).and.
     &            max(d(215),comnew(215)).gt.0d0) then
                  probe=comnew
                  stprobe=s
                  step=fdiff
                  itemin=data
                  if(d(26).gt.0d0) then
                     itemin=basein
                     fdiff=0d0
                  endif
                  itemin(4)=-1d0
                  pay=max(d(215),probe(215))
                  itemin(50)=anint(100d0*pay+1d-6)/100d0
c Preserve the election found by mechoice. Feedback from the
c care credit can put the unrounded tax just below half a cent.
                  melect=1
                  call nlaw(itemin,lawyr)
                  melect=0
                  call statax(itemin,lawyr+int(extnd(79)),comnew)
                  if(d(26).gt.0d0) then
                     fbase=comnew(1)
                     if(.not.qbiout) sbase=comnew(74)
                  else
                     fnew=comnew(1)
                     if(.not.qbiout) snew=comnew(74)
                  endif
                  fdiff=step
                  comnew=probe
                  s=stprobe
               endif
               frate =100.d0*(fnew - fbase)/fdiff
               srate =100.d0*(snew - sbase)/fdiff
            endif
            ftan  = comnew(72)
         endif
10       continue
         srate = twn(srate,-99.d0,999.d0)
         frate = twn(frate,-99.d0,999.d0)
         if(isexe) then
c Clean the saved Oregon return after the marginal passes.
c The federal amounts here are still in nominal dollars.
           if(istate.eq.38.and.lawyr+int(extnd(79)).ge.2008) then
              base=fagibase(data,d,1d0)
              bump=d(2)-base
              d(2)=orprint(base)
              d(29)=orprint(max(0d0,d(29)-bump))
              d(69)=orprint(max(0d0,d(69)-bump))
              t(3)=orprint(t(3))
              t(7)=orprint(t(7))
c Without the mill, restore half-cent ties before formatting.
              if(npass.gt.0.and.fdiff.ne.0d0) then
c Subtracting two nearly equal taxes loses digits in the rate.
                 tol=epsilon(sold)*max(abs(sold),abs(snew))
                 srate=sign(abs(srate)+min(1d-6,
     &              400d0*tol/abs(fdiff)),srate)
              endif
              sold=rndhi(sold)
              t(13)=rndhi(t(13))
              d(24)=rndhi(d(24))
           endif
c Preserve half-cent ties exposed by removing the dividend
c marker. Only adjust display values after both tax passes.
           lawst=lawyr+int(extnd(79))
           if(agimill(lawyr).gt.0d0.and..not.qbiout.and.
     &        ((istate.eq.19.and.(lawst.lt.2003.or.
     &          (lawst.gt.2008.and.lawst.le.2021).or.
     &          lawst.ge.2025)).or.
     &         (istate.eq.33.and.lawst.ge.1983.and.
     &          (lawst.lt.2022.or.data(105).le.0d0)).or.
     &         (istate.eq.34.and.lawst.ge.1989.and.
     &          lawst.le.2015).or.
     &         (istate.eq.45.and.lawst.ge.2021))) then
              t(7)=orprint(t(7))
              t(13)=orprint(t(13))
              if(sold.gt.0d0) sold=rndup(sold)
           endif
           call out
     &   (mtr,idtl,x,size(x),fold,sold,fica,frate,srate,ficar,data)
         else
c           return
         endif
         data(mtr) = datmtr
         if(mtr.eq.12) data(176) = dat176
11    continue
      if(idtl.eq.6) then 
         write(*,1000) (data(i),i=1,220),(comnew(i),i=1,220)
1000  format(22(10f9.0/)///22(10f9.2/)/)
      endif
      if(lastrec) goto 999
      if(idtl.eq.5) goto 999
c A web request holds one return.
      if(isexe.and.list(1).le.0) goto 999
      goto 100
998   continue
      if(nrec.gt.0) then
      write(*,*)'TAXSIM:Insufficient values in record ' 
     & ,nrec+1
      if(i.ne.nuse)write(*,*)'TAXSIM: ',nuse,' items expected '
     & ,'but',i,'were found. At or near record ',csvrow(1)
      write(*,*) 'TAXSIM:Last good read was record ',data(100),
     & ' state ', data(6), ' for year ',data(101), 'nrec',nrec
      write(*,*) (csvrow(ii),ii=1,nuse)
      endif
993   write(*,*)'TAXSIM:Conversion error at record:',nrec+1
      write(*,*)'TAXSIM:Record:','"',trim(line),'"'
      write(*,*)'TAXSIM:Item:',i-1
      call logline(line)
      stop 993
999   continue
      if(nrec.eq.0) then 
        write(*,*) 'TAXSIM: No records read. Communication problem?' 
      endif
      call stop
      end
