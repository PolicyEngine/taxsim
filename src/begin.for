
      subroutine begin(line,list,nuse,nx,vars,dnames)
      implicit double precision(a-z)
      integer nx,i,j,list(nx),nuse,iostat,ispost,nfirst
      double precision ages(10)
      integer limits(4),left(5),sample(5),missing,k
      double precision supplied(4)

c fill namelist taxdat in common xcom from nmls OR list
c from line of var names.
 
c nnames number of known vars in names
c dnames list of names in data first line
c nlist max number of vars in data
c x(i) = z(list(i)) converts ith data element into appropriate place in x
c z(0) must be zero for this to work for missing data elements
      character(len=16) dnames(nx)
      character(len=1024) line,nmls,uparms,params
      character(len=16) vars(2,nx),wide(1024)
      character(len=1) c
      character(len=48) bver,bcmt
      logical isexe,agevars,depvars,ispuf,iend,exist,uisplit,cut
      common/linecut/cut
      common/parms/exist,uparms      
      common/uisplitc/uisplit
      logical haspui,webui
      common/puicol/haspui,webui
      common/comexe/isexe,agevars,depvars,ispuf
      namelist /taxdat/ params, fileToUpload,
     &  taxsimid,  year  ,    state ,   mstat ,  page,
     6  sage    ,  depx  ,    dep13 ,   dep17 ,  dep18,
     1  pwages  ,  swages,    dividend, intrec,  stcg,
     6  ltcg    ,  otherprop, nonprop,  pension, gssi,
     2  ui      ,  transfers, rentpaid, proptax, otheritem,
     6  childcare, mortgage,  scorp ,   pbusinc, pprofinc,
     3  sbusinc  , sprofinc,  idtl,     mtr,     pui,
     6  sui     ,  dep6  ,    dep19 ,   opt1,    opt1v,
     4  opt2    ,  opt2v ,    age1  ,   age2,    age3,
     6  age4    ,  age5  ,    age6  ,   age7,    age8,
     4  age9    ,  age10 ,    psemp ,   ssemp ,  statefip
        common/xcom/
     &  taxsimid, year  ,    state ,   mstat ,  page,
     &  sage    , depx  ,    dep13 ,   dep17 ,  dep18,
     1  pwages  , swages,    dividend, intrec,  stcg,
     &  ltcg    , otherprop, nonprop,  pension, gssi,
     2  ui      , transfers, rentpaid, proptax, otheritem,
     &  childc  , mortgage,  scorp ,   pbusinc, pprofinc,
     3  sbusinc , sprofinc,  idtl,     mtr,     pui,
     &  sui     , dep6  ,    dep19 ,   opt1,    opt1v,
     4  opt2    , opt2v ,    age1  ,   age2,    age3,
     &  age4    , age5  ,    age6  ,   age7,    age8,
     5  age9    , age10 ,    psemp   , ssemp ,  statefip
      data ispost/0/
      pui=0
      sui=0
      line=" "
      nmls=" "
      params=" "
      do 1 i=1,nx
         dnames(i) = " "
         list(i) = 0
1     continue
      line='                                                  '
      nuse=nx
      call getline(line,iend)
      call logline(line)
      agevars=.false.
      uisplit=.false.
      haspui=.false.
      webui=.false.
      depvars=.false.

c Here for http GET input:
      if(index(line,'&idtl=').gt.0) then
c The headerless namelist has slots for both spouses.
         webui=.true.
         haspui=.true.
         nmls(1:8) = '&taxdat '
         i=1
         do 3 j=10,1014
            if(line(i:i).eq.'&') then
              nmls(j:j)=","
              i=i+1
            elseif(line(i:min(i+2,len(line))).eq.'%22') then
              nmls(j:j)='"'
              i=i+3
            elseif(line(i:min(i+2,len(line))).eq.'%3D') then
              nmls(j:j)='='
              i=i+3
            else
              nmls(j:j)=line(i:i)
              i=i+1
            endif
            if(i.gt.len(line)) goto 4
            if(line(i:i).eq." ") goto 4
3        continue
4        continue
         do i=10,1024
            if(nmls(i:i).eq.' ') then
              nmls(i:i)="/"
              exit
            else if(nmls(i:i).eq."+") then
               nmls(i:i)=" "
            endif
         enddo
c         write(*,*)'nmls',nmls
c         open(status="scratch",unit=10)
c         write(10,*) nmls
c         read(10,taxdat)
         childcare=0
c A count that the request doesn't give, or leaves blank, keeps
c this value.
         dep6=-999
         dep13=-999
         dep17=-999
         dep18=-999
         dep19=-999
         read(nmls,taxdat)
c The shared block has another name for child care costs.
         childc=childcare
c A web form can send every field, so only a positive age or count
c says how old the children are. Ages win over counts if every
c dependent has one.
         ages=(/age1,age2,age3,age4,age5,age6,age7,age8,age9,age10/)
         nage=count(ages.gt.0)
         largest=max(dep6,dep13,dep17,dep18)
         depvars=largest.gt.0.and.nage.lt.depx
c Leave excessive counts for check to reject by name.
         if(largest.gt.depx) depvars=.true.
         agevars=nage.gt.0.and..not.depvars
         missing=0
         if(depvars.and.nage.gt.0.and.largest.le.depx) then
c Counts include children whose ages we know. Subtract them
c before using a wider count for an omitted one. Without dep6
c assume no additional children under six.
            limits=(/6,13,merge(18,17,year.eq.2021),19/)
            sample=(/5,10,16,limits(3),19/)
            missing=int(depx-nage)
            supplied=(/max(0d0,dep6),dep13,dep17,dep18/)
            left(5)=missing
            do i=4,1,-1
               left(i)=left(i+1)
               if(supplied(i).ge.0) left(i)=max(0,int(supplied(i))
     &            -count(ages.gt.0.and.ages.lt.limits(i)))
            enddo
c Narrower counts set a minimum for wider ones.
            do i=2,4
               left(i)=max(left(i),left(i-1))
            enddo
            if(left(4).gt.missing) then
               write(*,*) 'TAXSIM: Ages and counts exceed depx'
               stop 1
            endif
            if(depx.gt.size(ages)) then
               write(*,*) 'TAXSIM: Mixed input exceeds 10 ages'
               stop 1
            endif
            k=0
            do i=1,10
               if(ages(i).gt.0.or.k.ge.missing) cycle
               k=k+1
               ages(i)=sample(1+count(left.lt.k))
            enddo
            nage=nage+k
            agevars=.true.
            depvars=.false.
         endif
c Without a count a dependent without an age is a child of 10, as if
c the request had no ages.
         if(agevars) then
            do i=1,10
               if(ages(i).le.0.and.nage.lt.depx) then
                  ages(i)=10
                  nage=nage+1
               endif
            enddo
         endif
         if(depvars) then
c A count that isn't given takes the next wider one, up to depx, as
c in a CSV file.
            if(dep18.lt.0) dep18=depx
            dep18=max(dep6,dep13,dep17,dep18)
         endif
         age1=ages(1)
         age2=ages(2)
         age3=ages(3)
         age4=ages(4)
         age5=ages(5)
         age6=ages(6)
         age7=ages(7)
         age8=ages(8)
         age9=ages(9)
         age10=ages(10)
c Name the counts in the request, as a CSV header does.
         if(depvars) then
            if(dep6.ge.0)  dnames(1)='dep6'
            if(dep13.ge.0) dnames(2)='dep13'
            if(dep17.ge.0) dnames(3)='dep17'
            if(dep18.ge.0) dnames(4)='dep18'
            dep6=max(dep6,0d0)
            dep13=max(dep13,0d0)
            dep17=max(dep17,0d0)
            dep18=max(dep18,0d0)
            dep19=max(dep19,0d0)
         else
            dep6=0
            dep13=0
c The verbose report uses dep13 to list ages and birth years.
c Keep that count for mixed requests only.
            if(missing.gt.0)
     &         dep13=count(ages.gt.0.and.ages.lt.13)
            dep17=0
            dep18=0
            dep19=0
         endif
         uparms="$params " // trim(params) // "/"
         return
      elseif(index(line,"mstat").gt.0.and.
     &       index(line,"year").gt.0) then
c Here for CSV file. Collect only
c variable list from first line of csv. Write csv header.
c delete UTF-8 BOM
         if(line(1:1).eq.char(239)) line=line(4:)
         read(line,*,end=7) dnames
7        continue
c The loop below stops at the first empty name or at the last slot,
c and the program reads no column after that. Stop if one has a name.
         if(cut) then
            write(*,'(a)') ' TAXSIM: ERROR The header is over 1024'//
     &      ' characters. Columns past that would be ignored.'
            stop 901
         endif
         wide=' '
         read(line,*,end=12) wide
12       continue
         nfirst=nx+1
         do 13 i=nx,1,-1
            if(wide(i).eq.' ') nfirst=i
13       continue
         do 14 i=nfirst,size(wide)
            if(wide(i).eq.' ') goto 14
            if(nfirst.le.nx) write(*,'(a,i0,a)')
     &         ' TAXSIM: ERROR Column ',nfirst,' has no name.'
            if(nfirst.gt.nx) write(*,'(a,i0,a)')
     &         ' TAXSIM: ERROR The header has over ',nx,' columns.'
            write(*,'(3a)') ' TAXSIM: Column ''',trim(wide(i)),
     &      ''' would be ignored.'
            stop 901
14       continue
         do 9 i=1,nx
            if(dnames(i).eq.' ') goto 99
            do 8 j=1,nx
               if(dnames(i)(1:3).eq."age") agevars=.true.
               if(dnames(i)(1:3).eq."sui") uisplit=.true.
               if(dnames(i).eq."pui") haspui=.true.
               if(dnames(i)(1:3).eq."dep".and.
     &            dnames(i)(1:4).ne."depx") depvars=.true.
               if(dnames(i).eq.vars(1,j)) then 
                  list(i) = j
               endif
8             continue
c Ignored columns share the extra slot outside the tax inputs.
            if(dnames(i).eq.'taxact'.or.dnames(i).eq.'twol'.or.
     &         dnames(i).eq.'issue'.or.dnames(i).eq.'dummy')
     &         list(i)=nx+1
            if(list(i).eq.0) then 
               write(*,*) "TAXSIM: ERROR '",trim(dnames(i)),
     &         "' is not a taxsimtest input variable."

               do 11 j=1,16
                  c=dnames(i)(j:j)
                  if(c.ge.' '.and.c.le.'~') goto 11
                  write(*,*) "TAXSIM: Name with unprintable character"
                  write(*,'(a22,z2)') "TAXSIM: Hex value is:",c
11             continue
               stop 901
             endif
9        continue
99       continue
         nuse = i-1
      else      
         write(*,*) 'TAXSIM: Version of  2026120313'
         call bldver(bver,bcmt)
         write(*,'(2a)') ' TAXSIM: Release: ',trim(bver)
         write(*,'(2a)') ' TAXSIM: Commit: ',trim(bcmt)
         write(*,*) 'TAXSIM: Need at least mstat and year'
         write(*,*) 'line(1:131)='
         write(*,*) line(1:131)
         if(index(line,"ersion").gt.0) stop
         stop 25
      endif
      return
      end
