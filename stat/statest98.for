      program statest98
      implicit double precision(a-h,o-z)
      common / newshr / comnew(255)
      common/year/k,db,id,eps,law
      common/dindiv/data(255)
      dimension istate1(36),young1(36,4),aged1(36,4)
      dimension data11(4),data20(4),data12(4),data91(4)
      data istate1/3,5,6,7,8,9,11,12,13,14,15,16,17,18,19,20,21,
     &23,24,26,27,28,32,33,34,35,36,37,38,40,41,45,46,47,49,50/
c--------------------------
c     State #6 Colorado
c  old cpls:                              #3(-$82)-$62; #4(1806)$1845
c  Diff looks like Colorado doesn't have Social Security Benefits Exempt(?)
c     State #7 Connecticut
c  old cpls:            #2($2143)$1381
c  Diff : Connecticut for #2 didn't take Social Security Benefits Exempt
c     State #8 Delaware
c  old cpls:            #2($3100)$2131
c  Diff looks like for #2 Rudy didn't take SS deduction
c     State #9 District of Columbia
c  young cpls: #1($1930)$1740; #2($5639)$5450 ; #3($2989)$2800; #4($7178)
c  Diff is $190 in tax, what means $2000(st.ded) in taxinc
c     State #11 Georgia
c  old cpls:    #1(-$10)-$30; #2($2257)$1422 ; #3($90)$80; #4($3241)$2476
c  Diff : Rudy didn't give the exemption from taxable portion of SS benefits
c     State #12 Hawaii
c  young cpls:                #2($5413)$5063 ; #3($2655)$2581; #4($7033)$6520
c  old   cpls:                                                 #4($3408)$3257
c  Diff: we allowed statax to deduct in itemized deductions
c     State #13 Idaho
c  young cpls: #1($889)$869  ; #2($3993)$3974; #3($1759)$1739; #4($5321)$5302
c  old   cpls: #1($101) $51  ; #2($2527)$2478; #3( $579) $530; #4($3955)$3906
c  Diff : Rudy didn't take Grocery Credit and dodn't pay to the building fund
c     State #16 Iowa
c  young cpls:                 #2($4371)$3404; #3($2014)$1650; #4($5826)$4451
c  old   cpls:                 #2($2679)$2440; #3( $749) $516; #4($3637)$3411
c  Diff : UNKNOWN!!!
c     State #18 Kentucky
c  young cpls: #1($1242)$1387; #2($3802)$3730; #3($2127)$2056; #4($4774)$4702
c  old   cpls: #1(  $81)  $62; #2($1099) $990; #3( $826) $788; #4($1961)$2571
c  Diff for young cpls is $145 or $72 what means $2400 or $1200(st.ded)
c      State #19 Louisiana
c  young cpls: #1($ 725)$ 457; #2($2134)$1715; #3($1105)$ 835; #4($2834)$2185
c  old   cpls: #1($ 167)$  73; #2($ 735) $595; #3( $395) $148; #4($1375)$1115
c      State #20 Maine
c  old   cpls:                 #2($3251)$2069;                 #4($4645)$3565
c  diff : Taxable part of ss benefits is not subtracted from fed AGI
c      State #23 Michigan
c  old   cpls:                                           #4($3253)$1848
c  diff : because of unknown reason pensions and ssb are not subtractions
c      State #27 Montana
c  young cpls:                 #2($4548)$4153;                 #4($6223)$5319
c  old   cpls:                 #2($3957)$3500;                 #4($5628)$4698
c  diff : stded is max between stded and fed taxes. Rudy took stded w/o fedtax
c      State #28 Nebraska
c  old   cpls:                 #2($2472)$2297
c  diff : Rudy didn't give a Personal exemption credit to just one couple
c      State #32 New Mexico
c  old   cpls:                 #2($2420)$2493 ;#3($69)$0
c  diff : Rudy didn't double retirement deduction for #3,
c         the reason for #2 unknown
c      State #34 North Carolina
c  old   cpls:   #1($392)$158; #2($2575)$2300; #3($884)$ 647; #4($3806)$3530
c diff: Rudy didn't take up to $4000 retirement exclusion
c      State #35 North Dakota
c  young cpls: #1($ 633)$ 333; #2($3556)$1382; #3($1744)$ 567; #4($4886)$2018
c  old   cpls: #1($ 167)$73  ; #2($3237)$1220; #3($ 452)$ 248; #4($4545)$1863
c  diff is in using long form for calculations instead of short one
c     State #36 Ohio
c  old   cpls: #1($223)$0; #2($2258)$1353; #3( $541)$347; #4($3031)$2181
c  diff :Rudy didn't take Retirement Income and Senior Citizen's Credits
c  and didn't subtract taxable portion of ssa
c     State #37 Oklahoma
c  old   cpls:                   #3($679)$552
c  diff :Oklahoma has two methods for calculating taxes. It looks like the second
c  method for the third couple wasn't used.
c     State #38 Oregon
c  old   cpls:                          #3( $1005)$1130
c  diff :the reason could be in Retirement Income Credit. We didn't give this
c  credit to the second couple using worksheet
c     State #47 Virginia
c  young cpls: #1($ 1037)$ 991; #2($3283)$3237; #3($1679)$1633; #4($4214)$4168
c  old   cpls:                  #2($1697) $825;                 #4($2618)$1836
c  diff for young tax is $46 what means $800 in taxable income(looks like Rudy
c  didn't give one exemption)
c  diff in old tax is $782 (looks like Rudy didn't give $12000 as the second
c  old deduction and $1600 as 2 exemptions  )
c  ---------------------
      data young1/487.,217.,403.,32.,1134.,1740.,937.,1641.,
     &            869.,772.,895.,1012.,624.,1387.,457.,534.,1477.,
     &            1000.,951.,762.,952.,526.,387.,1054.,1100.,
     &            333.,624.,988.,1478.,641.,775.,909.,594.,991.,
     &            874.,1322.,
     1            1776.,2405.,2192.,2364.,3814.,5450.,3277.,5062.,
     2            3974.,1943.,2223.,3404.,2730.,3730.,1715.,3599.,
     3            4358.,2718.,3892.,2656.,4153.,2573.,2782.,5064.,
     4            3804.,1382.,2373.,3721.,4931.,2662.,3505.,3380.,
     5            2465.,3237.,2994.,4320.,
     a            838.,639.,958.,306.,1889.,2800.,1603.,2581.,1739.,
     b            1106.,1274.,1650.,1014.,2056., 837.,1310.,2300.,
     c            1491.,1660.,1331.,1849.,951.,945.,2056.,1851.,
     d             567.,1074.,1768.,2423.,1092.,1552.,1631.,1012.,
     e            1633.,1371.,2223.,
     x            2395.,3843.,3002.,3182.,4932.,6989.,4249.,6520.,
     y            5302.,2429.,2773.,4451.,3768.,4702.,2186.,4976.,
     z            5552.,3431.,5188.,3619.,5319.,3655.,3989.,6886.,
     q            4938.,2018.,3148.,4855.,6390.,3887.,4639.,4356.,
     s            3599.,4168.,4047.,5418./
      data aged1/0.,0.,-284.,0.,0.,618.,-30.,49.,51.,117.,466.,0.,
     &         144.,62.,0.,83.,231.,48.,129.,123.,140.,95.,0.,105.,
     &         158.,73.,0.,137.,112.,143.,0.,0.,132.,0.,173.,0.,
     1         1076.,1111.,986.,1381.,2131.,3640.,1422.,1100.,2478.,
     2          579.,1599.,2440.,2489.,990.,595.,2069.,3004.,726.,
     3         3564.,2476.,3500.,2297.,2493.,3130.,2300.,1220.,1353.,
     4         2577.,3287.,2348.,635.,3131.,2175., 825.,2350.,3771.,
     a         297.,31.,-62.,16.,476.,1278.,80.,812.,530.,473.,746.,
     b         516.,503.,788.,148.,363.,1013.,570.,723.,512.,454.,
     c         395.,0.,745.,647.,248.,347.,552.,1130.,489.,0.,0.,
     d         453.,0.,470.,1102.,
     x         1663.,2364.,1845.,2729.,3355.,5307.,2476.,3257.,3906.,
     y         1344.,2197.,3411.,3533.,2571.,1112.,3565.,4232.,1848.,
     z         4876.,3383.,4698.,3392.,3681.,5091.,3530.,1863.,2181.,
     q         3808.,4863.,3588.,1867.,4118.,3323.,1836.,3381.,4909./
      data data11/4251.,3638.,19027.,40556./
      data data20/9213.,27128.,5582.,19219./
      data data12/4240.,20272.,1331.,8836./
      data data91/10619.,16334.,13540.,14962./
      open(6,file='statest98.lst',status='unknown')
      write(6,*) 'Test State Tax Calculator: Rudy Penner'
      db=1.
      do 10 i=1,255
         data(i) = 0.
         comnew(i) = 0.
10    continue
c disallow separate filing
      data(3) = 1
      data(2) = 2
      data(7) = 2
c disallow income averaging
      data(96) = -1
c calling sequence for acircalc is:
c income,  deductions,law year, stateid, acir tax
      do 100 k = 1,4
         data(11) = data11(k)
         data(20) = data20(k)
         data(12) = data12(k)
         data(91) = data91(k)
         data(159) = data(20)+data(12)+data(91)+data(11)
         do 99 i = 1,36
           if (istate1(i).eq.21.or.istate1(i).eq.33)  go to 99
           data(9) = 2.
           data(85)  = data(11)
           call acircalc(data(11),0.,1998,istate1(i),aged1(i,k))
           agetax = comnew(74)
           data(9) = 0.
           wage = data(11)
           data(11) = data(11) + data(91) + data(20)
           gssb = data(91)
           data(91) = 0.
           pension = data(20)
           data(20) = 0.
           data(85)  = data(11)
           call acircalc(data(11),0.0d0,1998,istate1(i),young1(i,k))
           data(91) = gssb
           data(11) = wage
           data(20) = pension
           data(85)  = data(11)
           ytax = comnew(74)
c write statements
           diffyoung=abs(young1(i,k)-ytax)
           diffage  =abs(aged1(i,k)-agetax)
           if(diffyoung.ge.15.) write(6,*)
     &       istate1(i),k,          young1(i,k),ytax,diffyoung,' young'
           if(diffage.ge.15.) write(6,*)
     &       istate1(i),k,           aged1(i,k),agetax,diffage,' old  '
 99      continue
100   continue
      stop
      end
      subroutine acircalc(data11,data56,lawyr,idstate,thrs)
      common/calc/
     & hy,rent,agi,exemp,stded,xitded,taxinc,pcred,chcr,gcred,credit,rt
      common/year/k,db,id,eps,law
      common / newshr / comnew(255)
      common/dindiv/data(255)
      db=0.
      data(6)=idstate
      data(11)=data11
      data(56)=data56
      call nlaw(data,lawyr)
      call statax(data,lawyr,comnew)
      return
      end
