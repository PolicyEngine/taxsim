c   ****************************************************************************
c
c   FEDERAL TAX LAW  1960 to 2000
c   Modified 9/12/2000
c   National Bureau of Economic Research
c
c   New for 2000:  imputations must be called externally
c    - FORTRAN random number generator, based on record number (data100)
c    - Two earner imputation using SCF 1983 to 1995
c    - Social Security payroll tax calculator
c    - Education Credit imputation using 1995 CPS
c
c   See Fed2000.wk1 and Fed0699.wks for background calculations.
c   UNIT 10 is the output (.lst) file created by V2000.for
c
c   ****************************************************************************
c
      subroutine nlaw(data,lawyr)
      common /newshr/ comnew(255)
      dimension data(255)
      integer lawyr
c
      if (lawyr.lt.1960) then
         write (*,*) 'The value of LAWYR ',lawyr,'  out of bounds.  Be s
     &ure that lawyr is properly initialized. LAWYR must be at least 196
     &0.  Since NFILE is no longer used as an argument, the correct synt
     &ax is now:   CALL NLAW(DATA,LAWYR)'
        stop 666
      endif
      if (data(2).lt.1..or.data(2).gt.7.) then
         data(2) = 1.
         if (data(7).gt.1.) data(2) = 2.
         write(*,*) 'Fed2000 will impute data2:  ', data(2)
      endif
      if (lawyr.le.1978) call law60(data,lawyr)
      if (lawyr.ge.1979.and.lawyr.le.1986) call law79(data,lawyr)
      if (lawyr.ge.1987) call law87(data,lawyr)
c
      return
      end
c
c    ******************************************************************
c      Payroll Tax Calculator for tax Years 1960 to 1999
c      Share of husband/wives wages gotten from data(201)
c      Payroll tax value returned by comnew(75)
c      Employer contributions are fully borne by employee
c      1984 WILL BE FIXED AT A LATER DATE
c      Self Employment tax as an adjustment to AGI has to be
c         fixed for 1994, 1996, 1997, and 1999
c    *******************************************************************
      subroutine sstax(data,lawyr)
      dimension data(255)
      dimension ssmax(1960:1999),himax(1960:1999),trate(1960:1999)
      dimension hrate(1960:1999),strate(1960:1999),shrate(1960:1999)
      common /newshr/ comnew(255)
      common /ssa/
     &fica,fica1,fica2,oas,oas1, oas2,oasw1,oasw2,oasb1,oasb2,
     1share1,share2,hi,hi1,hi2, hiw1,hiw2,hib1,hib2,earn,
     2earn1,earn2,smax,hmax,wages, wage1,wage2,owrate,obrate,hwrate,
     3hbrate
c
      data ssmax/
     6   4800.,   4800.,   4800.,   4800.,   4800.,
     6   4800.,   6600.,   6600.,   7800.,   7800.,
     7   7800.,   7800.,   9000.,  10800.,  13200.,
     7  14100.,  15300.,  16500.,  17700.,  22900.,
     8  25900.,  29700.,  32400.,  35700.,  37800.,
     8  39600.,  42000.,  43800.,  45000.,  48000.,
     9  51300.,  53400.,  55500.,  57600.,  60600.,
     9  61200.,  62700.,  65400.,  68400.,  72600./
      data himax/
     6   4800.,   4800.,   4800.,   4800.,   4800.,
     6   4800.,   6600.,   6600.,   7800.,   7800.,
     7   7800.,   7800.,   9000.,  10800.,  13200.,
     7  14100.,  15300.,  16500.,  17700.,  22900.,
     8  25900.,  29700.,  32400.,  35700.,  37800.,
     8  39600.,  42000.,  43800.,  45000.,  48000.,
     9  51300., 125000., 130200., 135000.,   9e10 ,
     9   9e10 ,   9e10 ,   9e10 ,   9e10 ,   9e10 /
c
c  trate is the total tax rate (OASDI plus HI)
c  hrate is the HI rate
c  note that in 1984, employer contribution was only 6.7%
c
      data trate/
     6  .03000, .03000, .03125, .03625, .03625,
     6  .03625, .04200, .04400, .04400, .04800,
     7  .04800, .05200, .05200, .05850, .05850,
     7  .05850, .05850, .05850, .06050, .06130,
     8  .06130, .06650, .06700, .06700, .07000,
     8  .07050, .07150, .07150, .07510, .07510,
     9  .07650, .07650, .07650, .07650, .07650,
     9  .07650, .07650, .07650, .07650, .07650/
      data hrate/
     6  .00000, .00000, .00000, .00000, .00000,
     6  .00000, .00350, .00500, .00600, .00600,
     7  .00600, .00600, .00600, .01000, .00900,
     7  .00900, .00900, .00900, .01000, .01050,
     8  .01050, .01300, .01300, .01300, .01300,
     8  .01350, .01450, .01450, .01450, .01450,
     9  .01450, .01450, .01450, .01450, .01450,
     9  .01450, .01450, .01450, .01450, .01450/
c
c  Self Employment rates, strate is total tax rate, shrate is HI rate
c  in 1984-1989, there was a non-refundable credit?
c  2.7%(1984), 2.3%(1985) and 2.0%(1986-9)
c
      data strate/
     6 .04500, .04500, .04700, .05400, .05400,
     6 .05400, .06150, .06400, .06400, .06900,
     7 .06900, .07500, .07500, .08000, .07900,
     7 .07900, .07900, .07900, .08100, .08100,
     8 .08100, .09300, .09350, .09350, .11300,
     8 .11800, .12300, .12300, .13020, .13020,
     9 .15300, .15300, .15300, .15300, .15300,
     9 .15300, .15300, .15300, .15300, .15300/
      data shrate/
     6  .00000, .00000, .00000, .00000, .00000,
     6  .00000, .00350, .00500, .00600, .00600,
     7  .00600, .00600, .00600, .01000, .00900,
     7  .00900, .00900, .00900, .01000, .01050,
     8  .01050, .01300, .01300, .01300, .02600,
     8  .02700, .02900, .02900, .02900, .02900,
     9  .02900, .02900, .02900, .02900, .02900,
     9  .02900, .02900, .02900, .02900, .02900/
c
      share = data(201)
      share1 = 1.-share
      share2 = share
      wages = data(11)
      wage1 = wages*share1
      wage2 = wages*share2
      bus = max(0.,data(17))
      bus1 = bus*share1
      bus2 = bus*share2
      earn = bus+wages
      earn1 = wage1+bus1
      earn2 = wage2+bus2
c
      oas1 = 0.
      oas2 = 0.
      hi1 = 0.
      hi2 = 0.
      owrate = 2.*(trate(lawyr)-hrate(lawyr))
      obrate = strate(lawyr)-shrate(lawyr)
      hwrate = 2.*hrate(lawyr)
      hbrate = shrate(lawyr)
      smax = ssmax(lawyr)
      hmax = himax(lawyr)
c
      if (wage1.ge.smax) then
         oasw1 = owrate*smax
         oas1 = oasw1
      elseif (earn1.ge.smax) then
         oasw1 = owrate*wage1
         oasb1 = obrate*(smax-wage1)
         oas1 = oasw1+oasb1
      else
         oasw1 = owrate*wage1
         oasb1 = obrate*bus1
         oas1 = oasw1+oasb1
      endif
      if (wage1.ge.hmax) then
         hiw1 = hwrate*hmax
         hi1 = hiw1
      elseif (earn1.ge.hmax) then
         hiw1 = hwrate*wage1
         hib1 = hbrate*(hmax-wage1)
         hi1 = hiw1+hib1
      else
         hiw1 = hwrate*wage1
         hib1 = hbrate*bus1
         hi1 = hiw1+hib1
      endif
c
      if (wage2.ge.smax) then
         oasw2 = owrate*smax
         oas2 = oasw2
      elseif (earn2.ge.smax) then
         oasw2 = owrate*wage2
         oasb2 = obrate*(smax-wage2)
         oas2 = oasw2+oasb2
      else
         oasw2 = owrate*wage2
         oasb2 = obrate*bus2
         oas2 = oasw2+oasb2
      endif
      if (wage2.ge.hmax) then
         hiw2 = hwrate*hmax
         hi2 = hiw2
      elseif (earn2.ge.hmax) then
         hiw2 = hwrate*wage2
         hib2 = hbrate*(hmax-wage2)
         hi2 = hiw2+hib2
      else
         hiw2 = hwrate*wage2
         hib2 = hbrate*bus2
         hi2 = hiw2+hib2
      endif
c
      oas = oas1+oas2
      hi  = hi1+hi2
      fica1 = oas1+hi1
      fica2 = oas2+hi2
      fica = oas+hi
      comnew(75)  = fica
c
      return
      end
c
c  TWO EARNER IMPUTATION for 1979 TO 1999 -- Must be called externally
c    Lower earner's share returned by data(201)
c    Based on Total Earnings rather than AGI
c    Imputes SHARE OF EARNINGS going to primary and secondary earners
c    based on SCF data for tax years 1982, 1985, 1988, 1991 and 1994
c    note that 1995 SCF refers to Tax Year 1994 information
c    For interpolating in years for which SCF data is not available,
c    Gross Income is aged using nominal personal income per capita.
c    Capital income / gross income determines which sub-array to use
c    Set one of 3 columns = 0 capital income
c    Set two of 3 columns = 1-33% capital income share of total income
c    Set three of 3 columns = 34-100% capital income
c    Column1(in each set of 3) = zero secondary earnings
c    Column2(in each set of 3) = secondary earnings 1-25% of total
c    Column3(in each set of 3) = secondary earnings 26-50% of total
c    9 income classes in all years
c    (See fed0699 for older version of this imputation which uses the
c     1995 Bob Carroll W2 data, impute2.for for AGI stratified version)
c
      subroutine impute2(data,lawyr)
      common /newshr/ comnew(255)
      dimension data(255),yndx(1960:1999)
      dimension yclass(9)
      dimension cap82(3,3,9),cap85(3,3,9),cap88(3,3,9)
      dimension cap91(3,3,9),cap94(3,3,9)
      dimension x(3,3,9)
      logical in
      real income
c
c     Index of per capita nominal income (1995=1.000)
c
       data yndx /
c         0     1     2     3     4     5     6     7     8     9
     6 0.099,0.101,0.106,0.110,0.116,0.124,0.133,0.142,0.154,0.167,
     7 0.177,0.188,0.204,0.226,0.246,0.265,0.290,0.318,0.355,0.396,
     8 0.436,0.484,0.508,0.535,0.589,0.625,0.655,0.692,0.739,0.787,
     9 0.831,0.851,0.892,0.920,0.957,1.000,1.049,1.097,1.141,1.188/
c
      data yclass/ 25000., 50000.,75000.,100000.,150000.,200000,
     &            300000.,500000.,1.e20/
c
      data cap94 /
     &  73.17, 12.74, 14.09, 68.83, 15.12, 16.05, 95.01,  2.17,  2.82,
     &  36.52, 11.41, 52.07, 37.08, 12.42, 50.51, 56.07, 21.92, 22.01,
     &  18.22, 16.92, 64.86, 17.82, 28.01, 54.17, 59.66, 14.15, 26.19,
     &  14.25, 16.50, 69.25,  6.28, 33.89, 59.84, 29.63, 28.19, 42.19,
     &  13.06, 16.96, 69.98, 21.90, 29.70, 48.41, 22.03, 42.09, 35.88,
     &  13.60, 18.06, 68.34, 48.51, 19.00, 32.49, 26.83, 54.04, 19.13,
     &  33.05, 34.75, 32.20, 65.71, 23.38, 10.91, 42.65, 48.03,  9.32,
     &  56.32, 25.76, 17.92, 36.77, 48.86, 14.37, 86.43, 11.42,  2.16,
     &  57.16, 35.88,  6.96, 73.79, 19.95,  6.26, 59.69, 35.99,  4.32/
      data cap91 /
     &  83.61,  6.30, 10.09, 82.52, 14.45,  3.04, 94.92,  2.23,  2.85,
     &  22.86, 16.30, 60.84, 42.73, 19.38, 37.89, 61.86, 26.36, 11.77,
     &  15.31, 22.98, 61.71, 27.72, 23.87, 48.41, 62.23, 19.65, 18.12,
     &  14.23, 25.52, 60.25, 18.23, 23.39, 58.38, 28.93, 39.14, 31.93,
     &  14.14, 19.15, 66.71, 27.03, 27.17, 45.81, 28.91, 21.27, 49.82,
     &  22.38, 27.88, 49.74, 52.74, 17.26, 30.00, 21.96, 47.70, 30.34,
     &  34.02, 35.76, 30.23, 56.31, 22.81, 20.88, 58.26, 24.25, 17.49,
     &  36.17, 48.06, 15.78, 28.62, 69.36,  2.02, 59.23, 40.59,  0.18,
     &  59.79, 33.89,  6.32, 56.10, 41.39,  2.51, 53.82, 43.20,  2.99/
      data cap88 /
     &  68.65, 20.87, 10.48, 69.87, 12.18, 17.95, 78.59,  8.95, 12.46,
     &  30.68, 22.83, 46.49, 37.04, 32.88, 30.07, 42.68, 44.00, 13.31,
     &  18.93, 17.74, 63.33, 20.59, 31.79, 47.62, 36.28, 29.86, 33.86,
     &  14.85, 12.68, 72.47, 18.89, 24.30, 56.81, 38.47, 23.74, 37.79,
     &  20.20, 25.08, 54.72, 22.66, 22.04, 55.30, 37.02,  9.68, 53.30,
     &  20.38, 33.97, 45.65, 30.77, 45.49, 23.74, 48.69, 20.66, 30.65,
     &  48.01, 42.52,  9.47, 59.45, 34.48,  6.06, 87.66,  9.92,  2.42,
     &  25.90, 54.33, 19.77, 50.54, 44.02,  5.44, 78.37, 20.58,  1.04,
     &  81.83, 15.15,  3.02, 35.67, 64.25,  0.08, 29.85, 64.03,  6.12/
      data cap85 /
     &  85.35,  4.67,  9.98, 83.60,  0.79, 15.61, 94.52,  2.09,  3.39,
     &  32.79, 14.65, 52.57, 43.10, 22.52, 34.38, 57.93, 12.05, 30.02,
     &  29.62, 20.91, 49.48, 33.22, 28.66, 38.12, 75.29, 12.68, 12.03,
     &  13.80, 18.16, 68.04, 20.68, 31.26, 48.06, 57.65, 21.02, 21.33,
     &  15.46, 24.04, 60.50,  9.93, 49.04, 41.03, 58.70, 27.13, 14.17,
     &  26.14, 23.48, 50.38, 32.69, 20.27, 47.04, 60.62, 27.11, 12.27,
     &  40.38, 30.07, 29.55, 48.58, 34.21, 17.21, 86.67, 13.33,  0.00,
     &  58.48, 36.56,  4.96, 37.51, 53.96,  8.53, 84.75,  8.57,  6.68,
c  temporary patch using more reasonable numbers for line below
c    &  18.66, 23.45, 57.89, 50.51, 49.49,  0.00, 84.29, 15.71,  0.00/
     &  66.52, 29.40,  4.07, 55.81, 41.23,  2.96, 55.02, 40.60,  4.38/
      data cap82 /
     &  77.74,  9.68, 12.58, 83.84,  7.38,  8.79, 96.02,  1.39,  2.58,
     &  35.71, 13.49, 50.80, 58.96, 17.99, 23.05, 63.91, 18.70, 17.38,
     &  18.09, 27.82, 54.09, 32.74, 25.03, 42.23, 46.90, 22.02, 31.08,
     &  14.90, 14.88, 70.22, 30.90, 18.72, 50.38, 32.22,  7.28, 60.50,
     &  12.82, 27.13, 60.05, 26.67, 18.83, 54.50, 32.35, 49.75, 17.90,
     &  14.37,  0.56, 85.06, 35.42, 17.41, 47.16, 69.94,  6.70, 23.37,
     &  74.31, 22.08,  3.60, 70.58, 19.92,  9.51, 27.33, 63.15,  9.52,
     &  35.42, 33.76, 30.83, 79.92, 16.71,  3.37, 35.78, 61.60,  2.62,
     &  67.32, 32.68,  0.00, 57.69, 39.33,  2.98, 76.73, 19.19,  4.08/
c
      if (lawyr.lt.1979.or.lawyr.gt.1999) return
c
c  for non-joint filers, share is set to zero at the end of the routine
c  determine correct array to use and divide cell contents by 100
c
      if (in(lawyr,1979,1983)) then
         iyear = 1982
         do 1 i=1,3
         do 1 j=1,3
         do 1 k=1,9
1        x(i,j,k) = cap82(i,j,k)/100
      elseif (in(lawyr,1984,1986)) then
         iyear = 1985
         do 2 i=1,3
         do 2 j=1,3
         do 2 k=1,9
2        x(i,j,k) = cap85(i,j,k)/100
      elseif (in(lawyr,1987,1989)) then
         iyear = 1988
         do 3 i=1,3
         do 3 j=1,3
         do 3 k=1,9
3        x(i,j,k) = cap88(i,j,k)/100
      elseif (in(lawyr,1990,1992)) then
         iyear = 1991
         do 4 i=1,3
         do 4 j=1,3
         do 4 k=1,9
4        x(i,j,k) = cap91(i,j,k)/100
      else
         iyear = 1994
         do 5 i=1,3
         do 5 j=1,3
         do 5 k=1,9
5        x(i,j,k) = cap94(i,j,k)/100
      endif
c
c  Income terms used in imputation modules (see taxsim.ndx)
c
      earned = data(11)+max(0.,data(17))
      capinc = data(12)+data(14)+min(0.,data(17))+data(18)+data(19)+
     &         data(20)+data(21)+data(23)+data(24)+data(68)+data(70)+
     &         data(73)+data(74)+data(75)-data(76)+data(77)-data(78)+
     &         data(79)-data(80)+data(82)+data(91)
      income = earned+capinc
      ratio = 0.
      if (income.gt.0..and.capinc.gt.0.) ratio = min(1.,capinc/income)
      kratio = 1
      if (ratio.gt.0.) kratio = 2
      if (ratio.gt..3333) kratio = 3
c
c  determine earned income class
c
      xincome = earned*yndx(lawyr)/yndx(iyear)
      do 10 icat = 1,9
      if(xincome.lt.yclass(icat)) goto 20
10    continue
20    continue
c
c  determine spousal shares
c
      random = ran2(-abs(data(100)+1e6))
      if(random.lt.x(1,kratio,icat)) then
         share = 0.
      elseif(random.lt.x(1,kratio,icat)+x(2,kratio,icat)) then
         share = .25*random
      else
         share = .25+.25*random
      endif
c
      if (data(2).ne.2.) share = 0.
      data(201) = share
c
      return
      end
c
c  HOPE AND LIFETIME LEARNING CREDIT IMPUTATION: based on CPS95
c   FIX:  currently set to adjust total number of coeds to correct 1999 levels
c         We need to add lawyr as an argument, and adjust for other years.
c   This module is called internally, imputing HOPE and LIFE credits
c   without regard to phaseouts or refundability, determined by NLAW.
c
c   Each student is allowed only one of the two credits
c   Phasesout ranges indexed: $40-50,000 single, $80-100,000 joint
c   Hope credit is indexed.  Both HOPE and LIFE are nonrefundable.
c
c   1995 Enrollment  Total: 14.26m  Private: 3.17m  Public: 11.09m
c   College attendance imputed using CPS95
c   -  we impute age first according to income, then college attendance
c   -  we assume all 18-19 year olds are in year 1 or 2 of college and
c      20 year olds have a 50% chance of being in year 1 or 2.  Implies
c      a 35% chance those in the 18-24 year group are in year 1 or 2.
c   -  if you are 25 or older, you are never a dependent
c   -  if a dependent is in college, the taxpayer is not in college
c   -  income defined to be consistent with CPS and SCF income
c
      subroutine educate(data,hope,life)
      dimension data(255),coedd(3,5,9),coedx(3,5,9),a(4,5)
      real life,lifex,lifec,lifei,lifeo,income
      common /newshr/ comnew(255)
      common /educ/
     &coeds,coed,coedi,coedo,hopex, hopec,hopei,lifex,lifec,lifei,
     1lifeo,pop,child,a1824,a2529, a3034,a35,depadult,adults,type,
     2yclass,check
c
c  College attendance by income and family size
c  Dependent college students
c  Students   x   Income Class   x    Family Type
c  see fed2000_save.for for more readable coed matrices
c
       data coedd /
     & 100.,0,0,100.,0,0,100.,0,0,100.,0,0,100.,0,0,
     & 95.334,4.666,0,91.102,8.898,0,86.774,13.226,0,
     & 87.113,12.887,0,86.281,13.719,0,94.456,4.860,0.684,
     & 86.649,10.907,2.444,78.080,18.791,3.129,100.,0,0,
     & 84.256,9.666,6.078,94.639,4.082,1.280,
     & 80.756,14.257,4.987,79.366,20.634,0,
     & 76.714,3.102,20.184,75.790,24.210,0,100.,0,0,
     & 100.,0,0,100.,0,0,100.,0,0,100.,0,0,95.318,4.682,0,
     & 91.999,8.001,0,87.026,12.974,0,88.581,11.419,0,
     & 81.131,18.869,0,93.651,5.293,1.055,
     & 91.627,7.229,1.144,85.863,11.959,2.179,
     & 82.351,14.401,3.248,82.246,14.506,3.249,
     & 90.823,6.663,2.514,90.129,7.968,1.903,
     & 84.339,10.766,4.895,76.464,19.199,4.337,
     & 76.646,17.803,5.551,92.828,5.941,1.231,
     & 90.056,7.836,2.108,84.428,11.422,4.149,
     & 74.275,13.783,11.942,71.939,12.775,15.286/
c
c  Indepentent (taxpayer) college students, under 24
c  Students   x   Income Class   x    Family Type
c
       data coedx /
     & 95.797,4.203,0,99.483,0.517,0,99.628,0.372,0,
     & 99.698,0.302,0,100.,0,0,96.187,3.813,0,
     & 99.885,0.115,0,100.,0,0,100.,0,0,100.,0,0,
     & 98.851,1.149,0,100.,0,0,100.,0,0,100.,0,0,
     & 100.,0,0,99.046,0.954,0,100.,0,0,100.,0,0,
     & 100.,0,0,100.,0,0,98.414,1.196,0.390,
     & 98.848,1.063,0.089,99.505,0.495,0,
     & 99.735,0.265,0,100.,0,0,97.097,2.550,0.353,
     & 98.633,1.344,0.023,99.584,0.416,0,99.853,0.147,0,
     & 100.,0,0,98.798,1.202,0,99.481,0.519,0,
     & 100.,0,0,99.656,0.344,0,99.790,0.210,0,
     & 99.656,0.344,0,100.,0,0,99.754,0.246,0,
     & 100.,0,0,100.,0,0,99.917,0.083,0,100.,0,0,
     & 100.,0,0,100.,0,0,100.,0,0/
c
c  Older college students:  Age by Income Class Matrix for Taxpayers
c
      data a /
     1 11.795, 11.929, 10.292, 65.983,
     2  3.908, 11.759, 13.666, 70.667,
     3  1.183,  7.931, 13.150, 77.737,
     4  0.342,  5.111, 12.036, 82.512,
     5  0.359,  2.982,  9.104, 87.555/
c
c  Initialize Variables
c
      hopec = 0.
      hopei = 0.
      lifec = 0.
      lifei = 0.
      lifeo = 0.
c
c  Determine family type (k), income class (j) and dependent coeds (i)
c  We may want to  use deps (above) once the imputation debugged
c
      k = 1
      if (data(7).eq.1.and.data(8).eq.1.) k = 2
      if (data(7).eq.1.and.data(8).eq.2.) k = 3
      if (data(7).eq.1.and.data(8).ge.3.) k = 4
      if (data(7).eq.2.and.data(8).eq.0.) k = 5
      if (data(7).eq.2.and.data(8).eq.1.) k = 6
      if (data(7).eq.2.and.data(8).eq.2.) k = 7
      if (data(7).eq.2.and.data(8).eq.3.) k = 8
      if (data(7).eq.2.and.data(8).ge.4.) k = 9
      type = real(k)
c
c  Income terms used in imputation modules (see taxsim.ndx)
c
      earned = data(11)+max(0.,data(17))+data(82)
      capinc = data(12)+data(14)+min(0.,data(17))+data(18)+data(19)+
     &         data(20)+data(21)+data(23)+data(24)+data(68)+data(70)+
     &         data(73)+data(74)+data(75)-data(76)+data(77)-data(78)+
     &         data(79)-data(80)+data(91)
      income = earned+capinc
c difference2 added by DRF to avoid discontinuous marginal tax rates
      income = data(15)
      j = 1
      if (income.ge.25000.)  j = 2
      if (income.ge.50000.)  j = 3
      if (income.ge.75000.)  j = 4
      if (income.ge.100000.) j = 5
      yclass = real(j)
c
c  First Impute Dependent Coeds
c
      random = 100.*ran2(-abs(data(100)+2e6))
      if (random.le.coedd(1,j,k)) then
         coed = 0.
      elseif (random.le.coedd(1,j,k)+coedd(2,j,k)) then
         coed = 1.
      else
         coed = 2.
      endif
c
c  All students are given the mean spending level.
c    Mean tuition less grants:     Public        Private
c    Dependent students         76% - $1641   24% - $7259
c    Independent students       80% - $562    20% - $3473
c  35% under24 are assumed to be first year students (details above)
c  HOPE: first $1000 plus 50% of next $1000 per student
c  LIFE: 20% of first $5000 or $10,000 after 2002
c
      if (coed.ge.1.) then
         random = ran2(-abs(data(100)+3e6))
         if (random.le.0.266) hopec = 1321.
         if (random.gt.0.266.and.random.le.0.350) hopec = 1500.
         if (random.gt.0.350.and.random.le.0.844) lifec = 1641.
         if (random.gt.0.844) lifec = 7259.
      endif
      if (coed.eq.2.) then
         random = ran2(-abs(data(100)+4e6))
         if (random.le.0.266) hopec = hopec+1321.
         if (random.gt.0.266.and.random.le.0.350) hopec = hopec+1500.
         if (random.gt.0.350.and.random.le.0.844) lifec = lifec+1641.
         if (random.gt.0.844) lifec = lifec+7259.
      endif
c
c  Impute Independent Coeds
c
      random = 100.*ran2(-abs(data(100)+5e6))
      if (random.le.coedx(1,j,k)) then
         coedi = 0.
      elseif (random.le.coedx(1,j,k)+coedx(2,j,k)) then
         coedi = 1.
      else
         coedi = 2.
      endif
c
      if (coedi.ge.1.) then
         random = ran2(-abs(data(100)+6e6))
         if (random.le.0.280) hopei = 562.
         if (random.gt.0.280.and.random.le.0.350) hopei = 1500.
         if (random.gt.0.350.and.random.le.0.870) lifei = 562.
         if (random.gt.0.870) lifei = 3473.
      endif
      if (coedi.eq.2.) then
         random = ran2(-abs(data(100)+7e6))
         if (random.le.0.280) hopei = hopei+562.
         if (random.gt.0.280.and.random.le.0.350) hopei = hopei+1500.
         if (random.gt.0.350.and.random.le.0.870) lifei = lifei+562.
         if (random.gt.0.870) lifei = lifei+3473.
      endif
c
c  Impute older coeds
c  Determine the Age of Taxpayers based on Income
c  Ignore over65s -- TaxSim data does not currently support this.
c
c                  AGE1824  AGE2529  AGE3034   OVER34
c
c      LT 25k       11.7
c      25-50k        3.908   11.759   13.666   70.667
c      50-75k        1.183    7.931   13.150   77.737
c      75-100k       0.342    5.111   12.036   82.512
c      100k+         0.359    2.982    9.104   87.555
c
      adult = data(7)
      a1824 = 0.
      a2529 = 0.
      a3034 = 0.
      a35   = 0.
      random = 100*ran2(-abs(data(100)+8e6))
      if (random.le.a(1,j)) then
         a1824 = adult
      elseif (random.le.a(1,j)+a(2,j)) then
         a2529 = adult
      elseif (random.le.a(1,j)+a(2,j)+a(3,j)) then
         a3034 = adult
      else
         a35   = adult
      endif
c
c       AGE    Enrollment Population    Rate
c       0-18      (done in  previous module)
c       25-29     2.120     19.010     11.2%
c       30-34     1.236     21.860      5.7%
c       35+       2.747    128.210      2.1%
c
      coedo = 0.
      random = ran2(-abs(data(100)+9e6))
      if (a2529.ge.1..and.random.lt..112) coedo = 1.
      if (a3034.ge.1..and.random.lt..057) coedo = 1.
      if (a35.ge.1..and.random.lt..021.and.random.gt.0.) coedo = 1.
c
      random = ran2(-abs(data(100)+10e6))
      if (a2529.eq.2..and.random.lt..112) coedo = coedo+1.
      if (a3034.eq.2..and.random.lt..057) coedo = coedo+1.
      if (a35.eq.2..and.random.lt..021) coedo = coedo+1.
c
      random = ran2(-abs(data(100)+11e6))
      if (coedo.ge.1..and.random.le..80) lifeo = 562.
      if (coedo.ge.1..and.random.gt..80) lifeo = 3473.
c
      random = ran2(-abs(data(100)+12e6))
      if (coedo.eq.2..and.random.le..80) lifeo = lifeo+562.
      if (coedo.eq.2..and.random.gt..80) lifeo = lifeo+3473.
c
c  Parents of college students do not go to college and we make sure
c  we do not double count independent 18-24 year olds.
c
      if (coed.ge.1.) then
         coedo = 0.
         lifeo = 0.
      endif
c
c  Population and Education Totals.  Allowable education credits
c  determined in the law based on AGI phaseouts and tax liability.
c  Data161 is commented-out
c
      pop = data(7)+data(8)
      adults = a1824+a2529+a3034+a35
      coeds = coed+coedi+coedo
      hope = hopec+hopei
      life = min (1000.,.2*(lifec+lifei+lifeo))
      hopex = hope
      lifex = life
c     data(161) = hope+life
c
      return
      end
c
c    ******************************************************************
c              1960 to 1979 Law   (1979 law is not used)
c    ******************************************************************
c
      subroutine law60(data,lawyr)
      dimension data(255)
      integer sepret, lawyr
      real kghlim,ira,keogh,ints,iralim,iramax
      common /newshr/
     &tax,agi,zbr,divnet,fullcg, capgn,capded,schede,com09,retlim,
     1iralim,ira,kghlim,keogh,com15, dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,polcon, cded,taxy,regtax,taxinc,com30,
     3dedint,twoded,almpay,prfded,exded, pref,earny,psinc,com39,com40,
     4eacc,eti,etax,avrinc,acgtax,  acgsav,avrtax,calt,cacg,altax,
     5gencr,taxbc,chcr,elder,exagi, edcred,candid,credit,earncr,taxsoi,
     6eitc,offset,addmin,addtax,ti, rgrate,yad,exemps,alminy,almtax,
     7com71,rate,com73,statax,fica, com76,pretax,untax,ssagi,excess,
     8chicred,disab,amex,ssa,income, earned,capinc,comadd(168)
c
c  Marital status and sepret
c
      mstat=data(2)
      sepret=1
      nfile=2
      if(mstat.eq.1) then
        nfile=1
      elseif((mstat.eq.3).or.(mstat.eq.6)) then
        sepret=2
      elseif(mstat.eq.4.or.mstat.eq.7) then
        nfile=3
      endif
c
c   Taxable income
c
      div = data(12)
      if(div.gt.0.)then
        if(lawyr.le.1962) then
           divexc = 50.
        else
           divexc = 100.
        endif
        if(mstat.eq.2) divexc=divexc*2.
        divexc=min(div,divexc)
        divnet=div-divexc
      else
        divnet=0.
      endif
c
      ints=data(14)
c
c  capgn- taxable capital gains and losses.  Schedule D.
c
      capded = 0.
      caprat = .6
      if(lawyr.lt.1978) caprat = .5
      if(lawyr.eq.1978) caprat = .167 * .6 + .833 * .5
      if(lawyr.ge.1978) clslim = -3000./sepret
      if(lawyr.eq.1977) clslim = -2000./sepret
      if(lawyr.le.1976.and.lawyr.ge.1971) clslim = -1000./sepret
      if(lawyr.le.1970) clslim = -1000.
      fullcg=data(68)+data(70)
      capgn = fullcg
      if(fullcg.gt.0.) then
        if(data(70).gt.0.) then
          capded=caprat*data(70)
          if(data(68).lt.0.)
     &       capded= max(0.,fullcg*caprat)
          capgn=fullcg-capded
        endif
      else
        if(lawyr.le.1969) then
           capgn = max(clslim,fullcg)
        else
          if(data(70).lt.0.) capgn = 0.5*fullcg
          if((data(68).lt.0).and.(data(70).lt.0.))
     &       capgn=.5*data(70)+data(68)
          capgn = max(clslim,capgn)
        endif
      endif
c
c    schedule e income
c
      schede=data(72)+data(73)+data(74)+data(75)+data(77)+data(79)
c
c  ti - total income after exclusions
c
      ti=divnet+capgn+schede+data(11)+ints+data(17)+
     &(1.-caprat)*data(18)+
     &data(19)+data(20)+data(21)+data(22)+data(23)+data(24)
      earny = data(11)+max(0.,data(17))
      unearn = ti-earny
c
c  Adjustments to income 1960-79
c
      bus=data(17)+data(75)+data(79)
      retlim=max(0.,.15*bus)
      kghlim=min(retlim,7500.)
      keogh=min(data(28),kghlim)
      if(lawyr.le.1974) then
        ira=0.
      else
        iramax=3000./sepret
        busnet=max(0.,bus-keogh)
        iralim=min(data(11)+busnet,iramax)
        ira=min(data(29),iralim)
      endif
c
      preagi = divnet+capgn+schede+data(11)+ints+data(17)+data(18)+
     &         data(19)+data(20)+data(21)+data(22)+data(23)+data(24)-
     &           (ira+data(26)+data(27)+keogh+data(30)-data(62))
      exagi  = max(0.,preagi - 15000.)
      dislim = max(0.,5200. - exagi)
      disab  = min(dislim,data(25))
      twoded = 0.
      if (data(2).eq.2..and.lawyr.ge.1982) then
         wife     =  min(data(85),data(86))
         twoded   =  min(3000.,.1*wife)
         if (lawyr.eq.1982) twoded = min(1500.,.05*wife)
      endif
      adjust=ira+data(25)+data(26)+data(27)+keogh+data(30)+twoded
      if(lawyr.ge.1977) adjust = adjust+data(62)
c
c   AGI - ADJUSTED GROSS INCOME
c
      agi = ti-adjust
      agix = max(0.,agi)
c
c   ITEMIZED DEDUCTIONS SCHEDULE A
c           MEDICAL
c
      drugs = max(0.,data(48)-.01*agix)
      hins = min(150.,.5*data(47))
      edical = max(0.,drugs+data(47)-hins+data(49)-.03*agix)
      edical=edical+hins
c
c    CHARITY
c
      unchar = 0.
      cash = data(58)
      asset=data(59)+data(60)
      if(agi.lt.0) then
        cash = 0.
        asset = 0.
      else
        if(cash.gt..5*agi) then
          cash = 0.5*agi
          asset = 0.
        else
          unchar = 0.5*agi-cash
          asset = min(asset,0.5*agi,unchar)
          asset = max(0.,asset)
        endif
      endif
      char = cash+asset
c
c   CASUALTY OR THEFT LOSS
c
      cas = data(61)
c
c  POLITICAL CONTRIBUTIONS
c
      if (lawyr.le.1974) then
          polcon = min(50.,data(65))
          if(data(2).eq.2) polcon =   min(100.,data(65))
      else
          polcon = min(100.,data(65))
          if(data(2).eq.2) polcon =   min(200.,data(65))
      endif
      dedint = data(56)+data(57)
      deduc=edical+polcon+char+data(50)+data(51)+data(52)+
     &data(53)+data(54)+data(55)+dedint+
     &cas+data(63)+data(66)
      if(lawyr.eq.1973.or.lawyr.eq.1975) deduc = deduc+data(62)
      if(lawyr.le.1975) deduc = deduc+data(64)
c   ZBR for [1977,1979]
      if(lawyr.eq.1978.or.lawyr.eq.1977) then
        zbr = 2200.
        if(nfile.eq.2) zbr = 3200./sepret
      endif
      if (lawyr.eq.1979) then
        zbr = 2300.
        if(nfile.eq.2) zbr = 3400./sepret
      endif
c
c   Exemptions for 1960-1976
c
      exemps=data(7)+data(8)+data(9)+data(10)
      if((lawyr.le.1978).and.(lawyr.ge.1972)) then
        amex=750.*exemps
      else if(lawyr.eq.1971) then
        amex=675.*exemps
      else if(lawyr.eq.1970) then
        amex=625.*exemps
      else if(lawyr.le.1969) then
        amex=600.*exemps
      else
        amex=1000.*exemps
      endif
      if (lawyr.eq.1976) then
        if(nfile.eq.2) then
          stded=max(min(2800./sepret,.16*agix),2100./sepret)
        else
          stded=max(min(2400.,.16*agix),1700.)
        endif
      elseif (lawyr.eq.1975) then
        if(nfile.eq.2)then
          stded=max(min(2600./sepret,.16*agix),1900./sepret)
        else
          stded=max(min(2300.,.16*agix),1600.)
        endif
      elseif((lawyr.le.1974).and.(lawyr.ge.1972)) then
        stded=max(min(2000./sepret,.15*agix),1300./sepret)
      elseif (lawyr.eq.1971) then
        stded=max(min(1500./sepret,.13*agix),1050./sepret)
      elseif (lawyr.le.1970.and.lawyr.ge.1964) then
        stded=max(min(1000./sepret,.1*agix),min(1000./sepret,
     &     200./sepret+100.*exemps))
      elseif (lawyr.le.1962) then
        stded=min(1000./sepret,.1*agix)
      endif

c
c  deduc calculated to be the greater of total allowed
c  itemized deductions or the standard deduction
c  data(4) fixes the itemizer status of the individual for marginal
c  tax rate calculations if the value is -1 or -2
c
      cded = 0.
      excess = 0.
      if(data(4).eq.-1) zbr = 0.
      if(data(4).eq.-1) stded = 0.
      if(data(4).eq.-2) deduc = 0.
      if (lawyr.ge.1977) then
        if (deduc.gt.zbr) then
          cded=1.
          excess = deduc - zbr
        endif
        add105 = 0.
        if (data(105).eq.1..and.unearn.ge.1000.) then
c subtract ira so that when ira is limited by earnings, tax be smooth
           tmp105 = earny - ira
           if (cded.eq.1.) tmp105 = max(tmp105,deduc)
           add105 = max(0.,zbr-tmp105)
        endif
        yad = agi - deduc + zbr
        taxy = agi - excess - amex + add105
        if(taxy.lt.0) zbr = zbr + taxy
        taxy = max(0.,taxy)
        taxinc = max(0., agi - excess - zbr - amex)
      else
        yad = agi - deduc
        if (deduc .gt. stded) then
          cded = 1
        else
          deduc=stded
          zbr = stded
          cded = 0
        endif
        taxinc = max(0.,agi-deduc-amex)
      endif
c
      if(lawyr.le.1970.and.sepret.eq.2) then
         nfile1 = 1
      else
         nfile1 = nfile
      endif
c
c  Tax table calls
c
      if (lawyr .le. 1963)
     &    call tax62(regtax,regrat,nfile1,taxinc)
      if (lawyr.eq.1964)
     &    call tax64(regtax,regrat,nfile1,taxinc)
      if (lawyr.ge.1965.and.lawyr.le.1970)
     &    call tax70(regtax,regrat,nfile1,taxinc)
      if ((lawyr.ge.1971).and.(lawyr.le.1976))
     &    call tax74(regtax,regrat,nfile1,sepret,taxinc)
      if(lawyr.eq.1977.or.lawyr.eq.1978)
     &    call regtax77(regtax,regrat,nfile1,sepret,taxy)
      if(lawyr.eq.1979)
     &    call regtax79(regtax,regrat,nfile1,sepret,taxy)
      rate   =  regrat
      rgrate = rate
c
c   Alternative computation of tax (for capital gains)
c
      acgtax = -1.
      if (fullcg.gt.0..and.lawyr.le.1978) then
        cg1 = max(taxinc - capded,0.)
        if (lawyr.eq.1977.or.lawyr.eq.1978) then
            call regtax77(cgtx1,garb,nfile1,sepret,cg1)
        else if(lawyr.ge.1971.and.lawyr.le.1976) then
            call tax74   (cgtx1,garb,nfile1,sepret,cg1)
        else if(lawyr.ge.1965.and.lawyr.le.1970) then
            call tax70   (cgtx1,garb,nfile1,cg1)
        else if(lawyr.eq.1964) then
            call tax64   (cgtx1,garb,nfile1,cg1)
        else
            call tax62   (cgtx1,garb,nfile1,cg1)
        endif
        cgtx2 = .5*capded
        cgtx3 = 0.
c  Computation of cgtx3 and cgtx2 in Alternative Tax 1977 (Sch.D)
        if(lawyr.ge.1971.and.lawyr.le.1978) then
         if(lawyr.ge.1977) then
c  cgtx2 - line 27 part 4 Sch.D 1977
           cgtx2 = max(12500./sepret,cgtx2)
           if (capded * 2..le.50000./sepret) go to 424
           call regtax77(cgtx31,garb,nfile1,sepret,taxinc)
           call regtax77(cgtx32,garb,nfile1,sepret,cg1+25000./sepret)
c  Computation of cgtx3 in Alternative Tax  1975 (Sch.D)
         else
           subd = data(71)
           cg3  = max(taxinc,capded)
           if (subd.le.50000./sepret) go to 424
           subd = 50000./sepret
           call tax74   (cgtx31,garb,nfile1,sepret,cg3)
           call tax74   (cgtx32,garb,nfile1,sepret,cg1+subd*0.5)
         endif
        cgtx3  = cgtx31 - cgtx32
        endif
 424    acgtax = cgtx1 + cgtx2 + cgtx3
      endif
c
c  Preference Income
c
      if (lawyr.le.1978) then
        exded  = deduc - edical - data(62)-.6*agi
        if (exded.gt.agi*.4) exded = agi *.4
        if ((exded.lt.0.).or.(cded.eq.0.)) exded = 0.
        pref = capded + data(18)+data(81)+data(82)+data(83)+
     &         data(84)+data(85)+data(86)+data(87)+exded
      endif
      if (lawyr.eq.1979) then
        prfded = 0.
        prfddy = 0.
        prfded = deduc - edical - data(61) - data(50)
        prfddy = agi -   edical - data(61) - data(50)
        prfddy = max(0.,prfddy)
        exded  = prfded - .6*prfddy
        if ((exded.lt.0.).or.(cded.eq.0.)) exded = 0.
      endif
c
c  Maximum tax on earned income, data94 is personal service income
c
      etax = -1.
      if (lawyr.le.1979.and.lawyr.ge.1965) then
        earny = max(0.,          data(11) + .3*(data(17)+data(75)+
     &      data(76)+data(77)+data(79)))
        psinc = earny +data(20)+data(72)
        if (sepret.eq.2) go to 444
        if (agi.ne.0.) go to 4422
        eratio = 1.0
        go to 4424
 4422   eratio = min((psinc-data(138))/agi,1.0)
        if (eratio.le.0..or.agi.le.0.) go to 444
 4424   eti = taxinc*eratio - pref
        if(nfile1.eq.1) then
            if(lawyr.le.1970) ebot = 26000.
            if(lawyr.ge.1971.and.lawyr.le.1976) ebot = 38000.
            if(lawyr.eq.1977.or.lawyr.eq.1978) ebot = 40200.
            if(lawyr.eq.1979) ebot = 41500.
            if(lawyr.le.1970) eacc =  9030.
            if(lawyr.ge.1971.and.lawyr.le.1978) eacc = 13290.
            if(lawyr.eq.1979) eacc = 13392.
        endif
        if (nfile1.eq.2) then
            if(lawyr.le.1976) ebot = 52000./sepret
            if(lawyr.eq.1977.or.lawyr.eq.1978) ebot = 55200./sepret
            if(lawyr.eq.1979) ebot = 60000./sepret
            if(lawyr.le.1978) eacc = 18060./sepret
            if(lawyr.eq.1979) eacc = 19678./sepret
        endif
        if (nfile1.eq.3) then
            if(lawyr.le.1976) ebot = 38000.
            if(lawyr.eq.1977.or.lawyr.eq.1978) ebot = 40200.
            if(lawyr.eq.1979) ebot = 44700.
            if(lawyr.le.1970) eacc = 13360.
            if(lawyr.ge.1971.and.lawyr.le.1978) eacc = 12240.
            if(lawyr.eq.1979) eacc = 13961.
        endif
        etop = eti - ebot
        if (etop.le.0.) go to 444
        if (lawyr.le.1970) call tax70(partax,z,nfile1,eti)
        if (lawyr.ge.1971.or.lawyr.le.1976) call tax74(partax,z,
     &    nfile1,sepret,eti)
        if (lawyr.eq.1977.or.lawyr.eq.1978) call regtax77(partax,z,
     &    nfile1,sepret,eti)
        if (lawyr.eq.1979) call regtax79(partax,z,nfile1,sepret,eti)
        etax = regtax - partax +0.5*etop +eacc
      endif
 444  continue
c   Income Averaging 1960-79
      if (lawyr.lt.1965)  go to 462
      if (data(96).lt.0.) go to 462
      avrinc = taxinc - .3*data(96)
      if (avrinc.lt.3000.) go to 462
c    Income Averaging  1965 - 1970 only
      if (lawyr.ge.1965.and.lawyr.le.1970) then
        call tax70(atax1,arate1,nfile1,.3*data(96)+.2*avrinc)
        call tax70(atax2,arate2,nfile1,.3*data(96))
      endif
c  Income Averaging 1971 - 1976 only
      if (lawyr.ge.1971.and.lawyr.le.1976) then
        call tax74(atax1,arate1,nfile1,sepret,.3*data(96)+.2*avrinc)
        call tax74(atax2,arate2,nfile1,sepret,.3*data(96))
      endif
c  Income Averaging 1977 - 1978 only
      if (lawyr.ge.1977.and.lawyr.le.1978) then
        call regtax77(atax1,arate1,nfile1,sepret,.3*data(96)+.2*avrinc)
        call regtax77(atax2,arate2,nfile1,sepret,.3*data(96))
      endif
c  Income Averaging 1979 only
      if (lawyr.eq.1979) then
        call regtax79(atax1,arate1,nfile1,sepret,.3*data(96)+.2*avrinc)
        call regtax79(atax2,arate2,nfile1,sepret,.3*data(96))
      endif
c
      avrtax = 4.*(atax1 - atax2) + atax1
      go to 464
 462  avrtax = -1.
 464  continue
c
c  Combine alternative tax
c        calt = 0 regtax
c             = 1 alternative tax on gains
c             = 2 maximum tax
c             = 3 (1) and (2)
c             = 4 average tax
      altax  = regtax
      calt   = 0.
      acgsav = 0.
      if(acgtax.gt.0.) then
        acgsav  =  max(0.,regtax-acgtax)
        altax = regtax-acgsav
        calt    = 1.
      endif
      if (etax.gt.0.) then
        if (etax.lt.altax) then
            altax = etax
            calt  = 2.
        endif
        if (etax.lt.regtax.and.acgsav.gt.0.) then
            altax = etax - acgsav
            calt  = 3.
        endif
      endif
      if ( avrtax.gt.-1.and.avrtax.lt.altax) then
          altax = avrtax
          calt  = 4.
      endif
      tax = altax
c
c Tax Surcharge
c
      if(lawyr.eq.1968) tax = 1.075 * tax
      if(lawyr.eq.1969) tax = 1.1   * tax
      if(lawyr.eq.1970) tax = 1.025 * tax
      taxbc = tax
c   General tax credit 1976-1978 or
c   $30 personal exemption credit for 1975
      gencr = 0.
      if(lawyr.eq.1975) then
            gencr = 30.*exemps
      else if(lawyr.ge.1976.and.lawyr.le.1978) then
        if(data(2).eq.2.or.data(2).eq.5) then
            gencr = max (35.*exemps, min(180.,.02*(taxinc-3200.)))
        else
            gencr = max (35.*exemps,
     &                       min(180./data(3),.02*(taxinc-2200.)))
        endif
      endif
c
c  Credits
c
c  Child care credit   chr = 20% for 1976-1979
c
      if (lawyr.ge.1976) then
          chmax = 0.
          if (data(08).eq.1) chmax = 2000.
          if (data(08).ge.2) chmax = 4000.
          chwage = max(0.,data(11)+data(17))
          child = min(chmax,chwage,data(64))
          chr = 0.2
          chcr = child * chr
      else
          chcr = 0.
      endif
c
c   Limits for elderly
c
      if (lawyr.ge.1976) then
        exagi = agi - 10000./sepret
        if (nfile.eq.2) exagi = agi - 7500.
        if (exagi.lt.0) exagi = 0.
            eldlim = 2500.
        if ((nfile .eq. 2).and.(data(09).gt.1).and.(sepret.eq.1))
     &       eldlim = 3750.
        if ((nfile .eq. 2).and.(data(09).eq.1).and.(sepret.eq.2))
     &       eldlim = 1875.
        eldlim = .15*(eldlim - .5*exagi)
        if (eldlim.lt.0) eldlim = 0.
        elder = min(data(32),eldlim)
      else
        elder = data(32)
      endif
c
c   Credit for contributions to candidates for public office
c
      if (lawyr.ge.1972) then
         canlim =25.
         if(lawyr.eq.1979) canlim = 50.
         if (data(02).eq.2.) canlim = 2*canlim
         candid = min(canlim,data(35)/2)
      else
         candid = 0.
      endif
c
c Investment Credit
c
      if (lawyr.le.1962) then
         invest = 0.
      else
         invest =data(33)
      endif
c Foreign Tax Credit
      if (lawyr.le.1962) then
         forgn = 0.
      else
         forgn = data(34)
      endif
c Win Credit
      if (lawyr.le.1971) then
         win = 0.
      else
         win =data(36)
      endif
c Retirement income credit or Jobs Credit
      if (lawyr.eq.1960.or.lawyr.eq.1969.or.lawyr.eq.1976) then
         jobs = 0.
      else
         jobs =data(37)
      endif
c Residential Energy Credit
      if (lawyr.le.1974) then
          energy = 0.
      else
          energy =data(38)
      endif
c
      credit = chcr+candid+elder+gencr+win+energy+invest+
     &         forgn+jobs+data(40)
      credit = max(0.,min(credit,tax))
c
      tax    = max(0.,tax-credit)
      taxaft = tax
c
c  Earned Income Tax Credit
c
      earncr = 0.
      crmax = 400.
      ymax = 4000.
      rtbase = .1
      rtless = .1
      amax = 8000.
      if(lawyr.eq.1979) then
         crmax = 500.
         ymax = 6000.
         rtbase = .1
         rtless = .125
         amax = 10000.
      endif
      earned = data(11)+max(0.,data(17))
      earny = earned
      if(lawyr.ge.1975) then
         earncr =  min(crmax,rtbase*earned)
         if (agi.gt.ymax) earncr = max(0.,earncr-rtless*(agi-ymax))
         if (data(3).eq.2.or.data(8).eq.0.or.data(105).eq.1.or.
     &       agi.gt.amax.or.earned.gt.amax) earncr = 0.
      if(data(93).lt.0) earncr = 0.
      endif
c
c  Minimum tax 1970-79
c
      almtax = 0.
      addmin = 0.
      offset = .5*(tax+data(39)+data(40)+data(42) - credit)
      if (offset.lt.10000./sepret) offset= 10000./sepret
      credm  = chcr + candid + elder + data(38)
      addmin = max (0.,(data(81)-offset)*.15-credm)
      if (lawyr.eq.1979) then
            alminy = agi-amex-excess-zbr+capded+exded+
     &               (1.-caprat)*data(18)
            almtax = .1*(max(alminy-20000.,0.))+
     &      .1*(max(alminy-60000.,0.))+
     &      .05*(max(alminy-100000.,0.))
            tax = tax +addmin
            if(almtax.gt.tax.and.almtax.gt.0.)
     &         tax = almtax - min(data(34),almtax)
      endif
      if (lawyr.ge.1969.and.lawyr.le.1978) tax = tax + addmin
      almtax = max(0.,tax - taxaft)
      almpay = 0.
      if (almtax.gt.0.) almpay = 1.
c
c  taxsoi is the SOI definition of Total Tax, it does not include the
c  refundable portion of the EITC
c
      eitc = earncr
      if (tax.lt.eitc) then
         if (tax.gt.0.) eitc = tax
         if (tax.le.0.) eitc = 0.
      endif
      taxsoi = taxaft - eitc
      tax = tax - earncr
      pretax = max(regtax,altax,almtax,avrtax,(tax+eitc+credit))
      return
      end
c
c   Calculate regular taxes 1960-63
c
      subroutine tax62(tax,rate,nfile,taxinc)
      common /tab62/ ibeg(3),toptab(77),tmrtab(77),acctab(78)
      itab=ibeg(nfile)
      faster=taxinc
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate = tmrtab(itab)
      tax = acctab(itab)+(faster-toptab(itab-1))*rate
      return
      end
c
c   Calculate regular taxes 1964
c
      subroutine tax64(tax,rate,nfile,taxinc)
      common /tab64/ ibeg(3),toptab(91),tmrtab(91),acctab(92)
      itab=ibeg(nfile)
      faster=taxinc
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=acctab(itab)+(faster-toptab(itab-1))*rate
      return
      end
c
c   Calculate regular taxes 1965-1970
c
      subroutine tax70(tax,rate,nfile,taxinc)
      common /tab70/ ibeg(3),toptab(86),tmrtab(86),acctab(87)
      itab=ibeg(nfile)
      faster=taxinc
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=acctab(itab)+(faster-toptab(itab-1))*rate
      return
      end
c
c   Calculate regular taxes 1971-1976
c
      subroutine tax74(tax,rate,nfile,sepret,taxinc)
      common /tab74/ ibeg(3),toptab(86),tmrtab(86),acctab(87)
      integer sepret
      itab=ibeg(nfile)
      faster=taxinc*sepret
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret

      return
      end
c
c   Calculate regular taxes 1977-78
c
      subroutine regtax77(tax,rate,nfile,sepret,taxinc)
      common /law6077/ ibeg(3),toptab(89),tmrtab(89),acctab(90)
      integer sepret
      itab=ibeg(nfile)
      faster=taxinc*sepret
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret
      return
      end
c
c   Calculate regular taxes 1979
c
      subroutine regtax79(tax,rate,nfile,sepret,taxinc)
      common /law6079/ ibeg(3),toptab(52),tmrtab(52),acctab(53)
      integer sepret
      itab=ibeg(nfile)
      faster=taxinc*sepret
  10  itab=itab+1
      if(faster.le.toptab(itab)) go to 100
      go to 10
  100 continue
      rate=tmrtab(itab)
      tax=(acctab(itab)+(faster-toptab(itab-1))*rate)/sepret
      return
      end
c
c    ***************************************************************************
c             1979 to 1986 Law
c    ***************************************************************************
c
      subroutine law79(data,lawyr)
      dimension data(255)
      real ints,iramax,iralim,ira,keogh,kghmax,kghlim
      real jobs,invest,uxemp1(7),uxemp2(7)
      integer nfile,lawyr,datayr
      logical in
      common /psubr/ xndx, xnd(49)
      common /newshr/
     &tax,agi,zbr,divnet,fullcg,  capgn,capded,schede,com09,retlim,
     1iralim,ira,kghlim,keogh,com15, dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,polcon, cded,taxy,regtax,taxinc,com30,
     3dedint,twoded,almpay,prfded,exded, pref,earny,psinc,com39,com40,
     4eacc,eti,etax,avrinc,acgtax, acgsav,avrtax,calt,cacg,altax,
     5gencr,taxbc,chcr,elder,exagi, edcred,candid,credit,earncr,taxsoi,
     6eitc,offset,addmin,addtax,ti, rgrate,yad,exemps,alminy,almtax,
     7com71,rate,com73,statax,fica, com76,pretax,untax,ssagi,excess,
     8chicred,disab,amex,ssa,income, earned,capinc,comadd(168)
c
      data uxemp1   /20000.,25000.,3*20000.,0.,20000./
      data uxemp2   /12000.,18000.,3*12000.,0.,12000./
c
      xndx = 1.
      if (lawyr.eq.1985) xndx = 1.04
      if (lawyr.eq.1986) xndx = 1.08
      if (lawyr.eq.1987) xndx = 1.10
      if (lawyr.eq.1988) xndx = 1.14
      if (lawyr.eq.1989) xndx = 1.24
c
      datayr = int(data(103))
      mstat = data(02)
      sepret = data(03)
      nfile = int(filing(mstat,1.,2.,3.,2.))
c
      div = data(12)
      ints = data(14)
      divexc = 100.
      if (data(2).eq.2.) divexc = 200.
      divexc = min(div,divexc)
      divnet = div-divexc
      if (lawyr.eq.1981) then
         divexc = 200.
         if (data(02).eq.2.) divexc = 400.
         divexc = min(div+ints,divexc)
         divnet = div+ints-divexc
         ints = 0.
      endif
c
c     Capital gains
c
      caprat = .6
      if (lawyr.le.1977) caprat = .5
      clslim = -2000./sepret
      if (lawyr.ge.1978) clslim = -3000./sepret
      capded = 0.
      fullcg = data(68)+data(70)
      if(datayr.gt.1986.and.datayr.lt.1989) fullcg=fullcg+data(90)
      capgn = fullcg
      if (fullcg.gt.0.) then
         if (data(70).gt.0.) then
            capded = data(70)*caprat
            if (data(68).lt.0.)
     &         capded = max(0.,(data(70)+data(68))*caprat)
            capgn = fullcg-capded
         endif
      else
         if (data(70).lt.0.) capgn = 0.5*fullcg
         if ((data(68).lt.0.).and.(data(70).lt.0.))
     &      capgn = data(68)+0.5*data(70)
         capgn = max(clslim,capgn)
      endif
c
c     Adjustments
c
      kghmax = 7500.
      if (in(lawyr,1982,1983)) kghmax = 15000.
      if (lawyr.ge.1984) kghmax = 30000.
      bus = data(17)+data(75)+data(79)
      retlim = max(0.,.15*bus)
      kghlim = min(retlim,kghmax)
      keogh = min(data(28),kghlim)
      iramax = 3000./sepret
      if (lawyr.ge.1981) iramax = 4000./sepret
      if (nfile.ne.2) iramax = iramax/2.
      busnet = max(0.,bus-keogh)
      iralim = min(data(11)+busnet,iramax)
      ira = min(data(29),iralim)
c
      schede = data(72)+data(73)+data(74)+data(75)+data(76)+
     &         data(77)+data(78)+data(79)
      preagi = divnet+capgn+schede+data(11)+ints+data(17)+data(18)+
     &            data(19)+data(20)+data(21)+data(22)+data(23)+
     &            data(24)-(ira+data(26)+data(27)+keogh+data(30)-
     &            data(62))
      disab = data(25)
      exagi = preagi-15000.
      if (exagi.lt.0.) exagi = 0.
      dislim = 5200.-exagi
      if (dislim.lt.0.) dislim = 0.
      if (disab.gt.dislim) disab = dislim
c
      twoded = 0.
      if (lawyr.ge.1982.and.data(02).eq.2.) then
         wife = max(0.,min(data(85),data(86)))
         twoded = min(3000.,.1*wife)
         if (lawyr.eq.1982) twoded = min(1500.,.05*wife)
      endif
      adjust = disab+ira+data(26)+data(27)+keogh+data(30)+data(62)+
     &            twoded
c
      ti = divnet+schede+data(11)+ints+data(17)+((1.-caprat)*
     &            data(18))+data(19)+data(20)+data(21)+data(22)+
     &            data(23)+data(24)
      earny =  data(11)+max(0.,data(17))
c
      if (capgn.lt.0.) capgn = -min(-capgn,max(ti,0.))
      unearn = ti-earny+capgn
      capded = max(0.,min(capded,ti+capgn))
      agi = ti-adjust+capgn
c
c     Unemployment compensation
c
      uxemp = uxemp1(mstat)
      if (lawyr.ge.1982) uxemp = uxemp2(mstat)
      untax = min(.5*max(data(82)+agi-uxemp,0.),data(82))
      if (lawyr.le.1978) untax = 0.
      agi = agi+untax
c
c     Ssa in agi
c
      ssagi = 0.
      ssa = max(0.,data(91))
      if (lawyr.ge.1984.and.ssa.gt.0.) then
         ssbase = agi+.5*ssa+twoded
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)
         ssbase = max(0.,ssbase-ssexcl)
         ssagi = min(.5*ssa,.5*ssbase)
         agi = agi+ssagi
      endif
c
c     Itemized deductions
c
      agix = max(0.,agi)
c
c     Medical
c
      drugs = data(48)-.01*agix
      if (drugs.lt.0.) drugs = 0.
      hins = .5*data(47)
      if (hins.gt.150.) hins = 150.
      if (lawyr.le.1982) edical = drugs+data(47)-hins+data(49)-.03*agix
      if (lawyr.ge.1983) edical = drugs+data(47)+data(49)-.05*agix
      if (edical.lt.0.) edical = 0.
      if (lawyr.le.1982) edical = edical+hins
c
c     Charity
c
      unchar = 0.
      cash = data(58)
      asset = data(59)+data(60)
      if (agi.lt.0.) then
         cash = 0.
         asset = 0.
      else
         if (cash.gt..5*agi) then
            cash = .5*agi
            asset = 0.
         else
            unchar = .5*agi - cash
            asset = min(asset,.5*agi,unchar)
            asset = max(0.,asset)
         endif
      endif
      char = cash+asset
c
      polcon = min(100.,data(65))
      if (data(02).eq.2.) polcon = min(200.,data(65))
      if (lawyr.ge.1979) polcon = 0.
c
      deduc = edical+polcon+data(50)+data(51)+data(52)+
     &            data(53)+data(54)+data(55)+data(56)+data(57)+
     &            data(61)+data(63)+data(66)
      if (lawyr.le.1981) deduc = deduc+char
      zbr = 2300.*xndx
      if (nfile.eq.2) zbr = (3400.*xndx)/sepret
      if (lawyr.le.1978) zbr = 2200.
      if (lawyr.le.1978.and.nfile.eq.2) zbr = 3200./sepret
c
c     Non-itemizer dedution for charitable contributions
c     1979-1981   no above the line contributions allowed
c     1982-1983   25% up to first $100 ($50 if sepret)
c     1984        25% up to first $300 ($150 if sepret)
c     1985        50% with no limit
c     1986        100%
c  Difference3
c
      cded = 0.
      excess = 0.
      charni = 0.
      if (in(lawyr,1982,1983))
     &    charni = min(25./sepret,char)
      if (lawyr.eq.1984)
     &    charni = min(75./sepret,.25*char)
      if (lawyr.eq.1985) charni = .5*char
      if (lawyr.eq.1986) charni = char
      if(data(4).eq.-1) zbr = 0.
      if(data(4).eq.-2) deduc = 0.
      if (lawyr.le.1981) then
        if (deduc.gt.zbr) then
          cded = 1.
          excess = deduc-zbr
        endif
      else
        if (deduc+char.gt.zbr+charni) then
           cded = 1.
           deduc = deduc + char
           excess = deduc - zbr
           charni = 0.
        else
          char = charni
        endif
      endif
c
c  depended limitations
c
      add105 = 0.
      if (data(105).eq.1..and.unearn.ge.1000.) then
         tmp105 = earny - ira
         if (cded.eq.1.) tmp105 = max(tmp105,deduc)
         add105 = max(0.,zbr-tmp105)
      endif
c
      exemps = data(7)+data(8)+data(9)+data(10)
      amex = 750.*exemps
      if (lawyr.ge.1979) amex = 1000.*exemps*xndx
      taxy = agi-excess-amex-charni+add105
      taxinc = agi-excess-amex-zbr-charni+add105
      if(taxy.lt.0) zbr = max(0.,zbr + taxy)
      if (taxy.lt.0.) taxy = 0.
      if (taxinc.lt.0.) taxinc = 0.
c
c     Regular tax
c
      if (lawyr.le.1978) call tax77(taxy,sepret,nfile,regrat,regtax)
      if (in(lawyr,1979,1981))
     &   call tax79(taxy,sepret,nfile,regrat,regtax,lawyr)
      if (lawyr.eq.1982) call tax82(taxy,sepret,nfile,regrat,regtax)
      if (lawyr.eq.1983) call tax83(taxy,sepret,nfile,regrat,regtax)
      if (lawyr.ge.1984) call tax84(taxy,sepret,nfile,regrat,regtax)
      tax = regtax
      rate = regrat
      rgrate = rate
      addtax=0.
c
c     Alternative computation of tax (for capital gains)
c
      acgtax = -1.
      if (fullcg.gt.0..and.lawyr.le.1978) then
         cg1 = taxinc-capded
         if (cg1.lt.0.) cg1 = 0.
         call tax77(cg1,sepret,nfile,garb,cgtx1)
         cgtx2 = 0.5*capded
         cgtx3 = 0.
         if (capded*2.0.le.50000./sepret) goto 424
         subd = data(71)
         if (subd.lt.50000./sepret) subd = 50000./sepret
         if (subd.ge.capded*2.) goto 424
         cgtx2 = 0.25*subd
         cg3 = taxinc
         if (capded.gt.taxinc) cg3 = capded
         call tax77(cg3,sepret,nfile,garb,cgtx31)
         call tax77(cg1+subd*0.5,sepret,nfile,garb,cgtx32)
         cgtx3 = cgtx31-cgtx32
424      acgtax = cgtx1+cgtx2+cgtx3
      endif
c
c     Preference income
c
      pref = 0.
      prfded = 0.
      prfddy = 0.
      exded = 0.
      if (cded.eq.1.) then
         if (lawyr.le.1978) then
            exded = max(0.,deduc-edical-data(61)-.60*agi)
            if (exded.gt.agi*.4) exded = agi*.4
            pref = capded+data(18)+data(81)+data(82)+data(83)+
     &             data(84)+data(85)+data(86)+data(87)+exded
         else
            prfded = max(0.,deduc-edical-data(61)-data(50))
            prfddy = max(0.,agi-edical-data(61)-data(50))
            exded = max(0.,prfded-0.6*prfddy)
         endif
      endif
c
c     Maximum tax on earned income
c
      etax = -1.
      earny = data(11)+max(0.,data(17))
      if (lawyr.le.1981) then
         if (earny.ge.0.) earny = data(11)+.3*(data(17)+data(75)+
     &      data(76)+data(77)+data(79))
         if (earny.lt.0.) earny = 0.
         psinc = earny+data(20)+data(72)
         if (sepret.eq.2.) goto 444
         if (agi.ne.0.) goto 4422
         eratio = 1.0
         goto 4424
4422     eratio = min((psinc-data(138))/agi,1.)
         if (eratio.le.0..or.agi.le.0.) goto 444
4424     eti = taxinc*eratio-pref
         if (nfile.eq.1) then
            if (lawyr.eq.1977) ebot = 38000.
            if (lawyr.eq.1978) ebot = 40200.
            if (lawyr.ge.1979) ebot = 41500.
            if (lawyr.le.1978) eacc = 13290.
            if (lawyr.ge.1979) eacc = 13392.
         endif
         if (nfile.eq.2) then
            if (lawyr.eq.1977) ebot = 52000./sepret
            if (lawyr.eq.1978) ebot = 55200./sepret
            if (lawyr.ge.1979) ebot = 60000./sepret
            if (lawyr.le.1978) eacc = 18060./sepret
            if (lawyr.ge.1979) eacc = 19678./sepret
         endif
         if (nfile.eq.3) then
            if (lawyr.eq.1977) ebot = 38000.
            if (lawyr.eq.1978) ebot = 40200.
            if (lawyr.ge.1979) ebot = 44700.
            if (lawyr.le.1978) eacc = 12240.
            if (lawyr.ge.1979) eacc = 13961.
         endif
         etop = eti-ebot
         if (etop.le.0.) go to 444
         if (lawyr.le.1978) call tax77(eti,sepret,nfile,z,partax)
         if (in(lawyr,1979,1981))
     &      call tax79(eti,sepret,nfile,z,partax,lawyr)
         if (lawyr.eq.1982) call tax82(eti,sepret,nfile,z,partax)
         if (lawyr.eq.1983) call tax83(eti,sepret,nfile,z,partax)
         if (lawyr.ge.1984) call tax84(eti,sepret,nfile,z,partax)
         etax = regtax-partax+0.5*etop+eacc
      endif
444   continue
c
c     Income averageing
c     Data(96): sum of taxinc for base period (4 years previous to 1984)
c     .3 is equal to 120%/4
c     .3*data(96) is 120% of average income in base period
c     avrinc      is excess of this period income over base
c     atax1       is tax on base plus .2 of excess for this year
c     atax2       is tax on base income
c     4*(atax1-atax2) is tax on excess spread over 4 years
      if (data(96).lt.0.) goto 462
      avrinc = taxinc-0.3*data(96)
      if (lawyr.ge.1979) avrinc = taxy-0.3*data(96)
      if (avrinc.le.3000.) goto 462
      if (lawyr.le.1978) then
         call tax77(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax77(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      if (in(lawyr,1979,1981)) then
         call tax79(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1,
     &      lawyr)
         call tax79(0.3*data(96),sepret,nfile,arate2,atax2,lawyr)
      endif
      if (lawyr.eq.1982) then
         call tax82(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax82(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      if (lawyr.eq.1983) then
         call tax83(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax83(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      if (lawyr.ge.1984) then
         call tax84(0.3*data(96)+0.2*avrinc,sepret,nfile,arate1,atax1)
         call tax84(0.3*data(96),sepret,nfile,arate2,atax2)
      endif
      avrtax = 4.*(atax1-atax2)+atax1
      goto 464
462   avrtax = -1.
464   continue
c
c   Combine alternative taxes -- amended 2/27/98 by Dan Feenberg
c   Select the lowest among the following 5 alternative taxes
c        calt = 0 regtax                                  comnew(28)
c        calt = 1 alternative tax on gains     (acgtax)   comnew(45)
c        calt = 2 maximum tax on earned income (etax)     comnew(43)
c        calt = 3 (1) and (2)                  (altax3)   comnew(46)
c        calt = 4 average tax                  (avrtax)   comnew(47)
c        calt (combined alternative taxes indicator)      comnew(48)
c        altax (combined alternative taxes)               comnew(50)
c
      altax = regtax
      calt = 0.
      acgsav = 0.
      if(acgtax.gt.0.) then
         acgsav = max(0.,regtax-acgtax)
         altax = regtax - acgsav
         calt = 1
      endif
      if(etax.gt.0.) then
        if(etax.lt.altax) then
           altax = etax
           calt = 2
        endif
        if(etax.lt.regtax.and.acgsav.gt.0) then
           altax = etax - acgsav
           calt = 3
        endif
      endif
      if(avrtax.gt.-1..and.avrtax.lt.altax) then
         altax = avrtax
         calt = 4
      endif
      taxbc = altax
c
c     Child care credit
c
      chmax = 0.
      if (data(08).eq.1.) chmax = 2000.
      if (data(08).ge.2.) chmax = 4000.
      if (lawyr.ge.1982) chmax = 1.2*chmax
      chwage = max(0.,data(11)+data(17))
      child = min(chmax,chwage,data(64))
      chr = 0.2
      if (lawyr.ge.1982) chr = max(.2,.3-max((agi-8000.)/200000.,0.))
      chcr = child*chr
c
c     Limits for elderly
c
      exagi = agi-10000./sepret
      if (nfile.ne.2) exagi = agi-7500.
      if (exagi.lt.0.) exagi = 0.
      eldlim = 2500.
      if (nfile.eq.2) then
         eldlim = 3750.
         if (data(09).eq.1.) eldlim = 2500.
         if (sepret.eq.2.) eldlim = 1875.
      endif
      if (lawyr.ge.1984) eldlim = 2.*eldlim
      eldlim = 0.15*(eldlim-0.5*exagi)
      if (eldlim.lt.0.) eldlim = 0.
      elder = min(eldlim,data(32))
c
c     Polical campaign credit
c
      canlim = 25.
      if (lawyr.ge.1979) canlim = 50.
      if (data(02).eq.2.) canlim = 2.*canlim
      candid = min(canlim,data(35)/2.)
      if (polcon.eq.0.) candid = min(canlim,(data(65)+data(35))/2.)
c
      invest = data(33)
      forein = data(34)
      win = data(36)
      jobs = data(37)
      energy = data(38)
      if (lawyr.ge.1982) win = 0.
      if (lawyr.ge.1986) energy = 0.
      if (lawyr.le.1983) then
         credit = chcr+candid+elder+win+energy+invest+
     &            forein+jobs+data(40)
      else
         credit = chcr+elder+forein+energy+candid+data(40)
      endif
      credit = min(credit,taxbc)
      tax = taxbc-credit
      taxaft = tax
c
c     Earned income credit
c
      earncr = 0.
      crmax = 500.
      ymax = 6000.
      rtbase = .1
      rtless = .125
      amax = 10000.
      if (lawyr.ge.1985) then
         crmax = 550.
         ymax = 6500.
         rtbase = .1
         rtless = .1222
         amax = 11000.
      endif
      earned = data(11)+max(0.,data(17))
      earncr =  min(crmax,rtbase*earned)
      if (agi.gt.ymax) earncr = max(0.,earncr-rtless*(agi-ymax))
      if (data(105).eq.1..or.data(3).eq.2.or.agi.gt.amax.
     &    or.earned.gt.amax.or.data(8).eq.0) earncr = 0.
      if(data(93).lt.0) earncr = 0.
c
c     Minimum tax
c
      almtax = 0.
      addmin = 0.
      if (lawyr.le.1981) then
         offset = 0.50*(tax+data(39)+data(40)+data(42)-credit)
         if (offset.lt.10000./sepret) offset = 10000./sepret
         credm = chcr+candid+elder+data(38)
         addmin = max(0.,(data(81)-offset)*.15-credm)
         if (lawyr.ge.1979) then
            alminy = agi-amex-excess-zbr+capded+exded+(1.-caprat)*
     &                  data(18)
            almtax = .10*(max(alminy-20000.,0.))+
     &                  .10*(max(alminy-60000.,0.))+
     &                  .05*(max(alminy-100000.,0.))
            tax = tax+addmin
            if ((almtax-forein).gt.tax.and.almtax.gt.0.)
     &         tax = almtax-min(forein,almtax)
         endif
         if (lawyr.le.1978) tax = tax+addmin
      endif
      if (lawyr.eq.1982) then
         offset = .5*(tax+data(39)+data(40)+data(42)-credit)
         if (offset.lt.10000./sepret) offset = 10000./sepret
         credm = chcr+candid+elder+data(38)
         addmin = max(0.,(data(81)-offset-earny)*.15-credm)
         tax = tax+addmin
         alminy = agi-excess-zbr-amex
c
c     Almoff is the amount of tax which credits can offset
c
         almoff = .1*max(alminy-20000./sepret,0.)+
     &               .1*max(alminy-60000./sepret,0.)
         alminy = alminy + exded + capded + (1.-caprat)*data(18)
         almtax = .1*max(alminy-20000./sepret,0.)+
     &               .1*max(alminy-60000./sepret,0.)
         almerr = almtax-min(almoff,credit-earncr-data(34))
         almerr = almtax-min(almerr,data(34))
         almerr = max(almerr,0.)
         if (almerr.gt.tax+earncr.and.almerr.gt.0.)
     &      tax = almerr-earncr
      endif
      if (lawyr.ge.1983) then
         offset = 30000.
         if (data(07).eq.2.) offset = 40000./sepret
         prfded = edical+char+data(61)+data(56)+data(57)
         prfded = max(prfded,zbr+charni)
         pref = capded+data(81)+(1.-caprat)*data(18)
         altagi = agi
c        if (lawyr.ge.1984.and.data(94).gt.1.) altagi = data(95)
         alminy = altagi-prfded+capded+data(81)+(1.-caprat)*data(18)
         almtax = .2*max(0.,alminy-offset)
         if ((almtax-forein).gt.tax.and.almtax.gt.0.)
     &      tax = almtax - min(almtax,forein)
      endif
      almtax = max(0.,tax-taxaft)
      almpay = 0
      if(almtax.gt.0) almpay = 1
c
c  taxsoi is the SOI definition of Total Tax, it does not include the
c  refundable portion of the EITC
c
      tax = tax + data(46)
      eitc = earncr
      if (tax.lt.eitc) then
         if (tax.gt.0.) eitc = tax
         if (tax.le.0.) eitc = 0.
      endif
      taxsoi = taxaft - eitc
      tax = tax - earncr
      pretax = max(regtax,altax,almtax,avrtax,(tax+eitc+credit))
      return
      end
c
c ******************************************************************************
c ******************************************************************************
c   Tax years 1986-2000, includes changes in the Tax Reform Acts of
c   1986 and 97.  For 2000 brackets, we use projections from Commerce
c   Clearing House (CCH)
c ******************************************************************************
c ******************************************************************************
c
      subroutine law87(data,lawyr)
      common /psubr/ xndx, apars(49)
      common /newshr/
     &tax,agi,zbr,divnet,fullcg,  capgn,capded,schede,com09,retlim,
     1iralim,ira,kghlim,keogh,ltg, dislim,adjust,drugs,hins,edical,
     2cash,asset,char,deduc,polcon, cded,taxy,regtax,taxinc,deducp,
     3dedint,twoded,almpay,dedphs,exded, pref,earny,psinc,com39,exclnet,
     4eacc,eti,etax,avrinc,acgtax, acgsav,avrtax,calt,cacg,altax,
     5gencr,taxbc,chcr,elder,exagi, edcred,candid,credit,earncr,taxsoi,
     6eitc,offset,addmin,addtax,ti, rgrate,yad,exemps,alminy,almtax,
     7addprf,rate,chr,statax,fica, com76,pretax,untax,ssagi,excess,
     8chicred,disab,amex,ssa,income, earned,capinc,edcr1,edcr2,getchi,
     9geted,childs,addcrd,chi1,chi2, alminy2,misc,busint,persin,xmoving,
     &casu,comadd(154)
c
      dimension data(255),zbrack(7),zbr87(7),xndxa(1987:2000)
      dimension pinta(1987:1991),dstded(1987:2000)
      real iramax,iralim,ira,keogh,kghmax,kghlim,misc,ltg
      real life,hope,income,newcred,line10
      integer nfile,datayr,lawyr
      logical in
c
c    ***************************************************************************
c     EITC   Earned Income Tax Credit Parameters
c       crmax :  maximum eitc (adjusted for inflation)
c       ymax  :  beginning of eitc phaseout   (2000 levels are 1999 levels
c       rtbase:  phasein rate = rtbase         adjusted by assumed inflation
c       rtless:  phaseout rate = rtless        of 2 percent)
c    ***************************************************************************
c     (&=zero dependents,  1=one dependent,  2=two plus dependents)
c
      dimension  crmax(1987:2000,0:2),   ymax(1987:2000,0:2)
      dimension rtbase(1987:2000,0:2), rtless(1987:2000,0:2)
      dimension amax(1987:2000,0:2)
c
      data crmax/
     &     0.,   0.,   0.,   0.,   0.,   0.,   0., 306., 318., 331.,
     &   332., 341., 347., 354.,
     1   851., 874., 910., 953.,1192.,1324.,1434.,2038.,2122.,2206.,
     1  2210.,2271.,2312.,2358.,
     2   851., 874., 910., 953.,1235.,1384.,1511.,2528.,3193.,3688.,
     2  3656.,3756.,3816.,3892./
      data amax/
     &     0.,    0.,    0.,    0.,     0., 0., 0., 9000., 9234.,
     &   9677., 9770.,10030.,10195.,10380.,
     1 15432.,18576.,19340.,20264.,21250.,22370.,23050.,23755.,24396.,
     1 25078.,25760.,26473.,26910.,27394.,
     2 15432.,18576.,19340.,20264.,21250.,22370.,23050.,25296.,26673.,
     2 28495.,29290.,30095.,30590.,31142./
      data ymax/
c           1      2      3      4      5      6      7      8
     &     0.,    0.,    0.,    0.,    0.,    0.,    0., 5000.,
     &  5200., 5410., 5450., 5600., 5700., 5814.,
     1  6920., 9840.,10240.,10730.,11250.,11840.,12200.,11000.,
     1 11440.,11900.,11950.,12300.,12500.,12750.,
     2  6920., 9840.,10240.,10730.,11250.,11840.,12200.,11000.,
     2 11440.,11900.,11950.,12300.,12500.,12750./
      data rtbase/
c          1     2     3     4     5     6     7     8     9    10
     & .0000,.0000,.0000,.0000,.0000,.0000,.0000,.0765,.0765,.0765,
     & .0765,.0765,.0765,.0765,
     1 .1400,.1400,.1400,.1400,.1670,.1760,.1850,.2600,.3400,.3400,
     1 .3400,.3400,.3400,.3400,
     2 .1400,.1400,.1400,.1400,.1703,.1840,.1850,.3000,.3600,.4000,
     2 .4000,.4000,.4000,.4000/
      data rtless/
c          1     2     3     4     5     6     7     8     9    10
     & .0000,.0000,.0000,.0000,.0000,.0000,.0000,.0765,.0765,.0765,
     & .0765,.0765,.0765,.0765,
     2 .1000,.1000,.1000,.1000,.1260,.1260,.1321,.1600,.1600,.1600,
     2 .1600,.1600,.1600,.1600,
     3 .1000,.1000,.1000,.1000,.1260,.1260,.1321,.1768,.2022,.2106,
     3 .2108,.2111,.2111,.2111/
c
      data iramax   /2000./
      data zbrack   /3000.,5000.,2500.,4400.,5000.,2500.,4400./
      data zbr87    /2540.,3760.,1880.,2540.,3760.,1880.,2540./
c
c  Inflation Indexing Parameters: estimates based on ratio of bracket
c  amounts.  For 2000, 2001 and later, we use 2.0% indexing factor.
c
      data xndxa /
     & 1.0000,1.0000,1.0414,1.0908,1.1435,1.2043,1.2406,1.2785,
     & 1.3117,1.3471,1.3600,1.3970,1.4200,1.4456/
c
      data pinta    /.65,.40,.20,.10,.00/
      data dstded   /4*500.,550.,3*600.,3*650.,3*700./
c
c     x2000 = 1.02**(lawyr-2000)
      if (lawyr.lt.2001) xndx = xndxa(lawyr)
c     if (lawyr.ge.2001) xndx = xndxa(2000)*x2000
      sepret = data(03)
      datayr = int(data(103))
c
c  Income terms used in imputation modules (see taxsim.ndx)
c
      earned = data(11)+max(0.,data(17))
      capinc = data(12)+data(14)+min(0.,data(17))+data(18)+data(19)+
     &         data(20)+data(21)+data(23)+data(24)+data(68)+data(70)+
     &         data(73)+data(74)+data(75)-data(76)+data(77)+
     &         data(79)+data(91)
      income = earned+capinc
c
c  Marital status
c  Function Filing: the format is Filing(MSTAT,V1,V2,V3,V4)
c  Where MSTAT is data(02)
c       V1    is the value of Filing if single
c       V2    is the value of Filing if filing jointly
c       V3    is the value of Filing if head of household
c       V4    is the value of Filing if filing separately
c
      mstat = data(02)
      nfile = int(filing(mstat,1.,2.,3.,2.))
c
c  Long Term CAPITAL GAINS
c   1987-1996 gains treated as ordinary income, 28% top rate
c   1997-2000 20% maximum rate after 5/3/97 (10% for 15% bracket)
c   Beginning 2001, 18% maximum rate (8% for 15% bracket) for assets
c   held 5 years or more
c   For 1997, 1/3 of LTG changed to short to reflect transition year
c   and holding period of 18 months after Jun97; ignore collectibles
c
      gshort = data(68)
      glong = data(70)
c     if (in(datayr,1981,1989)) glong = data(70)+data(90)
      if (lawyr.eq.1997) then
         gshort = gshort+.3333*data(70)
         glong = .6667*data(70)
      endif
      fullcg = gshort+glong
      ltg = 0.
      if(lawyr.ge.1997.and.fullcg.gt.0.) then
         if(glong.gt.0..and.gshort.ge.0.) ltg = glong
         if(glong.gt.0..and.gshort.lt.0.) ltg = fullcg
      endif
      capgn = fullcg
      capgn = max(capgn,-3000./sepret)
c
c  Schedule E is given without rent income or loss here
c  Rent will be added later
c
      schede = data(74)+data(75)+data(76)+data(77)+data(78)+
     & data(79)
      divnet = data(12)
      untax = data(82)
      ti = capgn+data(11)+divnet+data(14)+data(20)+
     &            data(22)+data(23)+data(72)+schede+data(17)+data(18)+
     &            data(21)+data(24)+data(19)+untax
c
c     Keoughs & ira
c
      retlim = max(0.,.15*(data(17)+data(76)))
      kghmax = 30000.
      keogh = min(retlim,kghmax,data(28))
      ira = 0.
c
      earny = data(11)+max(0.,data(17))
      earned = data(11)+data(17)
      wife = min(data(119),data(120))
      husb = max(data(119),data(120),earned-wife)
      husmax = min(husb,2000.)
      wifmax = min(wife,2000.)
      if (wifmax.lt.250.) wifmax = 250.
      iramax = 2000.
      if (data(02).eq.2.) iramax = husmax + wifmax
      ira = min(iramax,data(29))
c
c     Other adjustments
c
      exagi = max(0.,ti-15000.)
      dislim = 5200.-exagi
      if (dislim.lt.0.) dislim = 0.
      disab = min(data(25),dislim)
      amoving = data(26)
      if(lawyr.lt.1994) amoving = 0.
      adjust = disab+keogh+data(30)+data(62)+data(124)+amoving+data(27)
      adjust = adjust+0.5*data(43)
      agi = ti-adjust
c
c     Ssa in agi
c
      ssa = max(0.,data(91))
      ssagi = 0.
      if (ssa.gt.0.) then
         ymod = agi+data(41)+.5*ssa
         ssexcl = filing(mstat,25000.,32000.,25000.,0.)
         if (lawyr.le.1993) ssagi = min(ssa,max(0.,ymod-ssexcl))*.5
         if (lawyr.ge.1994) then
             xlin9 = max(0.,ymod-ssexcl)
             xlin11 = max(0.,xlin9 -
     &       filing(mstat,9000.,12000.,9000.,0.))
             xlin13 = .5 *
     &        min(xlin9,filing(mstat,9000.,12000.,9000.,0.))
             xlin14 = min(xlin13, .5*ssa)
             ssagi = min(.85*ssa, xlin14 + .85*xlin11)
         endif
         agi = agi+ssagi
      endif
c
c  Passive loss limitations apply only to rental losses
c  Non-rental losses are considered allowable if reported by the SOI
c  Pensions in AGI:  data(20)+data(72)   Total pensions:  data(139), not used
c
      rent = data(73)
c
c     Rental loss phaseout
c
      if(rent.lt.0) then
         phase1 = 100000./sepret
         phase2 = 150000./sepret
         rent = max(-25000./sepret,rent)
         if (agi.ge.phase2) rent = 0.
         if (agi.lt.phase2.and.agi.ge.phase1)
     *               rent = rent*(1-(phase2-agi)/(50000./sepret))
      endif
      ti = ti + rent
      agi = agi + rent
      schede = schede + rent
c
c     Phaseout of ira
c
      phase = filing(mstat,25000.,40000.,25000.,20000.)*xndx
      range = 10000.
      if (agi.gt.phase) then
         ira = ira*(1.-(agi-phase)/(range))
         if (ira.lt.0.) ira = 0.
      endif
      agi = agi-ira
      adjust = adjust+ira
      agix = max(0.,agi)
c
c     Deductions
c
      cash = data(58)
      asset = data(59)+data(60)
      if (agi.lt.0.) then
         cash = 0.
         asset = 0.
      else
         if (cash.gt..5*agi) then
            cash = .5*agi
            asset = 0.
         else
            unchar = .5*agi - cash
            asset = min(asset,.3*agi,unchar)
            asset = max(0.,asset)
         endif
      endif
      char = cash + asset
      misc = max(0.,data(63))
      misc = max(0.,misc-.02*agix)
      edical = data(47)+data(48)+data(49)
      edical = max(0.,edical-.075*agix)
      casu = data(61)
      casu = max(0.,casu-.1*agix)
c
c     Interest deduction
c
      persin = min(data(57),2000.)
      if (datayr.ge.1987) persin=data(121)
      if (lawyr.ge.1987.and.lawyr.lt.1991) then
         persin = pinta(lawyr)*persin
      else
         persin = 0.
      endif
      busint = max(0.,data(57)-persin)
      xid = max(0.,data(12)+data(14)+capgn)
      dedint = min(xid,busint)
      xmoving = data(26)
      if (lawyr.ge.1994) xmoving = 0
      deduc1 = char+data(50)+data(51)+data(54)+data(56)+misc+busint+
     &         persin+data(66)+xmoving
c      write(9,*) 'char',char,'data50',data(50),'data51',data(51),
c     &'data54',data(54)
c     &,'data56',data(56),'misc',misc,'busint',busint,
c     &'persin',persin,'data(66)',data(66),'xmoving',xmoving
      dedint = data(56)+busint+persin
      deduc2 = casu+edical+data(53)
c deducp - total amount of item. deductions before phaseout.
c Needed for state tax calculator
      deducp = deduc1+deduc2
c
c     Deduction phaseout  100,000   105,250   108,450   111,800
c                          1.1435     1.183    1.2406    1.2785
c
      dedphs = 0
      if (lawyr.ge.1991) then
         if (in(lawyr,1991,1996)) phase = (xndx/1.1435)*100000./sepret
         if (lawyr.eq.1997) phase = 121200./sepret
         if (lawyr.eq.1998) phase = 124500./sepret
         if (lawyr.eq.1999) phase = 126600./sepret
         if (lawyr.eq.2000) phase = 128950./sepret
c        if (lawyr.ge.2001) phase = x2000*(128950./sepret)
         dlim1 = .03*max(0.,agi-phase)
         dlim2 = .8*deduc1
         dedphs = min(dlim1,dlim2)
         deduc1 = deduc1 - dedphs
      endif
      deduc = deduc1+deduc2
c
      blind = data(09)+data(10)
      blind = 750.*blind*xndx
      blind = filing(mstat,blind,.8*blind,blind,blind)
      blind = trunc(blind,50.)
c
c   Zero bracket amount, includes calculations for dependent returns
c
      if (in(lawyr,1987,1996)) then
         zbr = trunc(zbrack(mstat)*xndx,50.)+blind
         if (lawyr.eq.1987) zbr = zbr87(mstat)+blind
         zbrmin = 500.
         if (lawyr.eq.1991) zbrmin = 550.
         if (lawyr.ge.1992) zbrmin = 600.
         earnkd = data(11)+max(0.,data(17)-data(124))
         if (data(105).eq.1.)zbr = max(zbrmin,min(zbr,earnkd))
      zbr = zbr + data(249)*zbrack(mstat)/zbrack(1)
      endif
c
      if (lawyr.ge.1997) blind = data(09)+data(10)
      if (lawyr.eq.1997) then
         if (mstat.eq.1) zbr = 4150.+1000.*blind
         if (mstat.eq.2) zbr = 6900./sepret+800.*blind
         if (mstat.eq.3) zbr = 6050.+1000.*blind
      elseif (lawyr.eq.1998) then
         if (mstat.eq.1) zbr = 4250.+1050.*blind
         if (mstat.eq.2) zbr = 7100./sepret+850.*blind
         if (mstat.eq.3) zbr = 6250.+1050.*blind
      elseif (lawyr.eq.1999) then
         if (mstat.eq.1) zbr = 4300.+1050.*blind
         if (mstat.eq.2) zbr = 7200./sepret+850.*blind
         if (mstat.eq.3) zbr = 6350.+1050.*blind
      elseif (lawyr.eq.2000) then
         if (mstat.eq.1) zbr = 4400.+1050.*blind
         if (mstat.eq.2) zbr = 7350./sepret+850.*blind
         if (mstat.eq.3) zbr = 6450.+1050.*blind
      endif
c
      if (lawyr.ge.1997) then
         zbrmin = 650.
         if (lawyr.ge.1998) zbrmin = 700.
         earnkd = data(11)+max(0.,data(17)-data(124))
         if (data(105).eq.1.)zbr = max(zbrmin,min(zbr,earnkd))
      endif
c
c  Itemized Deductions
c
      cded = 0.
      yad = agi
      excess = 0.
      if(data(4).eq.-1) zbr = 0.
      if(data(4).eq.-2) deduc = 0.
      if (deduc.gt.zbr) then
         cded = 1.
         yad = yad-deduc+zbr
         excess = deduc-zbr
      else
         edical = 0.
         deduc = 0.
      endif
c
c     Exemptions (round down to next lowest $50)
c     No exemption for dependent returns
c     Exemption amount increased by $50 each year after 1996, not by xndx
c     since this seems to be a long established pattern
c
      xmp = data(07)+data(08)
      amex = trunc(xmp*2000.*xndx/1.038,50.)
      if (lawyr.ge.1997) amex = xmp*(2650.+50.*(lawyr-1997))
      amex = amex + data(250)*xmp
      if (data(105).eq.1.) amex = 0.
c
c     Exemption phaseout
c
      ratio = 0.
      if (in(lawyr,1991,1996)) then
         exemphl =
     &     filing(mstat,100000.,150000.,125000.,75000.)*xndx/1.143
         if (agi.gt.exemphl) then
           ratio = 0.02*max(0.,(agi-exemphl)/(2500./sepret))
           amex = max(amex*(1.-ratio),0.)
         endif
      elseif (lawyr.ge.1997) then
         if (lawyr.eq.1997.or.lawyr.eq.1998)
     &      exemphl = filing(mstat,124500.,186800.,155650.,93400.)
         if (lawyr.eq.1999)
     &      exemphl = filing(mstat,126600.,189950.,158300.,94975.)
         if (lawyr.eq.2000)
     &      exemphl = filing(mstat,128950.,193400.,161150.,96700.)
c        if (lawyr.ge.2001) exemphl = trunc(x2000*
c    &       filing(mstat,128950.,193400.,161150.,96700.),50.)
         if (agi.gt.exemphl) then
           ratio = 0.02*max(0.,agi-exemphl)/(2500./sepret)
           amex = max(0.,(1.-ratio)*amex)
         endif
      endif
c
c taxable income
c
      if (data(105).ne.1.) then
        taxinc = max(0.,yad-amex-zbr)
      else
        if (lawyr.le.1997) then
           taxinc = max(0.,agi-min(zbr,max(dstded(lawyr),earny)))
        elseif (in(lawyr,1998,2000)) then
           taxinc = max(0.,agi-min(zbr,max(dstded(lawyr),earny+250.)))
        else
           depstd = dstded(2000)*1.03**(lawyr-2000)
           taxinc = max(0.,agi-min(zbr,max(depstd,earny+250.)))
        endif
      endif
c
c  surtax on 15% rate savings, only for 1988-90
c
c  difference4
      rsave = 0.
      tax2 = 0.
      saving = 0.
      if (in(lawyr,1988,1990)) then
         phase = filing(mstat,43150.,71900.,61650.,35950.)*xndx
         if (taxinc.gt.phase) then
            saving = filing(mstat,2320.5,3867.5,3107.0,3867.5)*xndx
            tax2 = .05*(taxinc-phase)
            rsave = .05
            if (tax2.gt.saving) then
               tax2 = saving
               rsave = 0.
            endif
         endif
      endif
c
c     Exemption surtax, only for 1988-1996
c
c  difference5
      tax3 = 0.
      rxmp = 0.
      if (in(lawyr,1988,1996)) then
         phase = filing(mstat,89560.,149250.,123790.,113300.)*xndx
         if (taxinc.gt.phase) then
            tax3 = .05*(taxinc-phase)
            rxmp = .05
            if (tax3.ge.amex*.28) rxmp = 0.
            if (tax3.gt.amex*.28) tax3 = amex*.28
         endif
      endif
      exemps = data(7)+data(8)
c
c     Regular tax.  Use taxin3 to avoid changing the value of taxinc
c     during tax table calculations.
c
      surtax = 0.
      taxin3 = taxinc
      if (lawyr.eq.1987) then
         call tax87(taxin3,sepret,nfile,regrat,regtax,data)
      elseif   (in(lawyr,1988,1990)) then
         call tax88(taxin3,sepret,nfile,regrat,regtax)
      elseif (in(lawyr,1991,1992)) then
         call tax91(taxin3,sepret,nfile,regrat,regtax,data)
      elseif(lawyr.eq.1993) then
         data68=data(68)
         data70=data(70)
         data(68)=0.
         data(70)=0.
         call tax93
     &   (taxin3,sepret,nfile,regrat,regtax,data,tax36,surtax,short)
         data(68)=data68
         data(70)=data70
         call tax93
     &   (taxin3,sepret,nfile,regrat,regtax,data,tax36,surtax,short)
      elseif(in(lawyr,1994,1996)) then
         call tax94
     &   (taxin3,sepret,nfile,regrat,regtax,data,tax36,surtax,short)
      elseif(lawyr.ge.1997) then
         call tax97
     &   (taxin3,sepret,nfile,regrat,regtax,ltg,lawyr)
      endif
c
      regtax = regtax+tax2+tax3
      taxbc = regtax
      tax = max(0.,regtax)
      rate = regrat
      rgrate = rate+rsave+rxmp
      addtax=0.
c
c Credits
c
c Foreign Tax Credit
      for = data(34)
c
c     Child care credit
c
      child = min(data(64),2400.*min(data(8),2.))
      child = min(child,earny)
      chr = .01*max(20.,30.-max((agi-10000.)/2000.,0.))
      chcr = chr*child + min(chr*child,.005*child)
c
c    Elder credit
c
      elder = data(32)
      exagi = agi-10000./sepret
      if (nfile.ne.2) exagi = agi-5000.
      if (exagi.lt.0.) exagi = 0.
      eldlim = 2500.*2.
      if (nfile.ne.2) goto 504
      eldlim = 3750.*2.
      if (data(9).eq.1.) eldlim = 2500.*2.
      if (sepret.eq.2.) eldlim = 1875.*2.
504   eldlim = 0.15*(eldlim-0.5*exagi)
      eldlim = max(eldlim,0.)
      if (elder.gt.eldlim) elder = eldlim
c
c    EARNED INCOME TAX CREDIT
c    crmax = credit max      ymax = beginning of phaseout range
c    rtbase = credit rate    rtless = phaseout rate
c    ieic = 0, 1, or 2 dependents.
c    after 1999, income limits are indexed by 3% but rates are left unchanged
c    data106 is children at home, data107 is children away from home
c    AGI and EARNED are limited by amax for eligibility of EIC
c
      earncr = 0.
      eic = min(data(8),2.)
      ieic = int(max(0.,min(eic,data(8)-data(107)-data(108))))
      earned = data(11)+max(0.,data(17))
      earncr =  min(crmax(lawyr,ieic),rtbase(lawyr,ieic)*earned)
      if (agi.gt.ymax(lawyr,ieic))
     &    earncr = max(0.,earncr-rtless(lawyr,ieic)*
     &    (agi-ymax(lawyr,ieic)))
      if (data(3).eq.2.or.data(105).eq.1.or.agi.gt.amax(lawyr,ieic).
     &           or.earned.gt.amax(lawyr,ieic))  earncr = 0.
      if(lawyr.lt.1994.and.data(8).eq.0) earncr = 0.
      if(data(93).lt.0) earncr = 0.
c
c  New credits from TRA97
c   Child Tax Credit, Additional Child Tax Credit, and Education Credits
c   Child Tax Credit is $400 per child in 1998, $500 per child in 1999
c      children under 17 are imputed based on figures from the SOI and
c      and the Statistical Abstract of the US
c   chpute = under 17 year old dependents
c   Education credit
c      edcr1 is the maximum amount, edcr2 incorporates income phaseouts,
c      educred incorporates non-refundability and stacking rules
c      (older credits applied first, child tax & education credits last)
c   Nonrefundability limits are apportioned evenly between Child and
c      Education credits whenever stacking becomes an issue.
c
      chicred = 0.
      edcred = 0.
      if (lawyr.ge.1998) then
         line10 = max(0.,tax-chcr-elder)
         ctcred = 0.
         addcrd = 0.
         ideps = int(data(8))
         if (lawyr.eq.1998) precrd = 400.*ideps*.7632
         if (lawyr.ge.1999) precrd = 500.*ideps*.7632
         cphase = 110000./sepret
         if (nfile.eq.1.or.nfile.eq.3) cphase = 75000.
         if (agi.gt.cphase) then
            excess = agi-cphase
            reduc = (excess/1000.)*50. + 25.
            precrd = max(0.,precrd-reduc)
         endif
         ctcred = min(precrd,line10)
         if (ideps.gt.2.) then
            cssmax = 68400.*xndx/xndxa(1998)
            ptax = .0765*min(cssmax,data(11)+max(0.,data(17)))
            line5 = max(0.,ptax-earncr)
            line8 = max(0.,precrd-ctcred)
            addcrd = min(line5,line8)
         endif
         chicred = ctcred+addcrd
c
c   education credit gotten from imputed value -- data(161)
c
         phase1 = 40000.*data(7)
         phase2 = 50000.*data(7)
         if (agi.gt.phase2.or.data(03).eq.2.) then
            edcred = 0.
         elseif (agi.gt.phase1) then
            edcred = data(161)*(phase2-agi)/(10000.*data(07))
         else
            edcred = data(161)
         endif
      endif
c
c  Stacking Credits: old credits first, child and education credits last
c
      newcred = edcred+chicred
      oldcred = chcr+elder+data(34)+data(37)+data(35)+data(40)
      totcred = newcred+oldcred
c
      getchi = 0.
      geted = 0.
      if (tax.le.oldcred) then
         chicred = 0.
         edcred = 0.
         hope = 0.
         life = 0.
      endif
      if (tax.gt.oldcred.and.tax.lt.totcred) then
         split = (tax-oldcred)/newcred
         chicred = split*chicred
         edcred = split*edcred
         hope = split*hope
         life = split*life
      endif
      if (chicred.gt.0.) getchi = 1.
      if (edcred.gt.0.) geted = 1.
      credit = oldcred+chicred+edcred
c
      tax = max(0.,tax-credit)
      taxaft = tax
c
c    Alternative Minimum Tax
c
      if(lawyr.ge.1993) then
         excl = filing(mstat,33750.,45000.,33750.,22500.)
      else
         excl = filing(mstat,30000.,40000.,30000.,20000.)
      endif
      phase = filing(mstat,112500.,150000.,112500.,75000.)
c
      if(lawyr.ge.1994) then
         if(agi.gt.175000./sepret) then
            almrat = .28
            almbak = 3500./sepret
         else
            almrat = .26
            almbak = 0.
         endif
      elseif(lawyr.eq.1993) then
         almrat=.26
         almbak = 0.
      elseif(lawyr.eq.1991.or.lawyr.eq.1992) then
         almrat=.24
         almbak = 0.
      else
         almrat=.21
         almbak = 0.
      endif
      if(cded.eq.1) then
        addprf = data(50)+data(51)+misc+data(66)+min(.25*agix,edical)
      else
        addprf = zbr
      endif
      pref = max(0.,addprf-zbr)
      alminy = max(0.,taxin3 + amex + dedphs + data(116) -.9*data(116)
     &         + addprf)
      phaseout = .25*max(0.,alminy-phase)
      exclnet = max(0.,excl-phaseout)
      alminc = max(0.,alminy-exclnet)
c
c  Starting in 1997, tax capital gains for purposes of the minimum tax
c  at no more than 20%.  We ignore the 10% rate due to complexity and
c  low probability that anyone will benefit from this rate
c
      if (lawyr.le.1996) then
         prealm = max(0.,almrat*alminc-almbak)
      elseif (lawyr.ge.1997) then
         if (ltg.gt.alminc) prealm = .2*alminc-almbak
         if (ltg.le.alminc) prealm = almrat*(alminc-ltg)-almbak+
     &       .2*ltg
         prealm = max(0.,prealm)
      endif
      almtax = max(0.,prealm-tax)
      almpay = 0.
      if (almtax.gt.0.) almpay = 1.
      tax = tax+almtax
c
c  taxsoi is the SOI definition of Total Tax, it does not include the
c  refundable portion of the EITC
c  data46 is computed other taxes, a residual
c
      tax = tax+data(46)
      eitc = earncr
      if (tax.lt.eitc) then
         if (tax.gt.0.) eitc = tax
         if (tax.le.0.) eitc = 0.
      endif
      taxsoi = taxaft - eitc
      tax = tax - earncr
      pretax = max(regtax,almtax,(tax+credit+eitc))
c
      return
      end
c
c   ****************************************************************************
c    Clinton tax increases for tax year 1993
c   ****************************************************************************
c
      subroutine tax93
     &(taxinc,sepret,nfile,rate,tax,data,tax36,surtax,short)
      dimension data(255)
      common /tab93/ ibeg(3),toptab(18),tmrtab(18),acctab(19)
      common /psubr/ xndx, apars(49)
      common /newshr/ comnew(255)
      itab = ibeg(nfile)
      acc = 0.
      cglong = min(data(70),data(68)+data(70))
      bot28 = toptab(itab+1)
      top28 = toptab(itab+2)
      taxin2=taxinc
      if(data(70).gt.0..and.cglong.gt.0..and.
     &    taxin2*sepret.gt.top28) then
        taxin3 = max(taxin2-cglong,bot28)
c       faster = (taxin3-cglong)*sepret
        faster = (taxin3)*sepret
      else
        taxin3 = taxin2
        faster = taxin3*sepret
      endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         rate=tmrtab(itab)
         acc=acc+rate*(toptab(itab)-toptab(itab-1))
         goto 10
200      continue
      rate = tmrtab(itab)
      taxncg = (acc+rate*(faster-toptab(itab-1)))/sepret
      excess = taxin2 - taxin3
      comnew(102)=excess
      tax = taxncg+.28*excess
      if (tax.le.0.) rate = 0.
      tax36 = 0.
      surtax = 0.
      taxinbk = (faster-toptab(itab-1))/sepret
      if(mod(itab,6).eq.4.or.mod(itab,6).eq.5) then
         short = (toptab(itab)-faster)/sepret
      else
         short = 0.
      endif
      along=toptab(itab)-faster
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then
         if(along.eq.0) along=34000
      endif
      tax36=0.
      surtax=0.
      if(mod(itab,6).eq.5) then
         tax36 = .05*taxinbk
         surtax = 0.
      elseif(mod(itab,6).eq.0) then
         tax36 = .05*(faster-toptab(itab-2))/sepret
         surtax = .036*taxinbk
      else
         tax36=0.
         surtax=0.
      endif
      if (tax.le.0.) rate = 0.
      return
      end
c
c   ****************************************************************************
c    Clinton tax increases for years beginning in 1994
c   ****************************************************************************
c
      subroutine tax94
     &(taxinc,sepret,nfile,rate,tax,data,tax36,surtax,short)
      dimension data(255)
      common /tab94/ ibeg(3),toptab(18),tmrtab(18)
      common /psubr/ xndx, apars(49)
      common /newshr/ comnew(255)
      itab = ibeg(nfile)
      acc = 0.
      blowup = xndx/1.2785
      cglong = min(data(70),data(68)+data(70))/blowup
      bot28 = toptab(itab+1)
      top28 = toptab(itab+2)
      taxin2=taxinc/blowup
      if(data(70).gt.0..and.cglong.gt.0..and.
     &   taxin2*sepret.gt.top28) then
        taxin3 = max(taxin2-cglong,bot28)
c       faster = (taxin3-cglong)*sepret
        faster = (taxin3)*sepret
      else
        taxin3 = taxin2
        faster = taxin3*sepret
      endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         rate=tmrtab(itab)
         acc=acc+rate*(toptab(itab)-toptab(itab-1))
         goto 10
200      continue
      rate = tmrtab(itab)
      tax = (acc         +rate*(faster-toptab(itab-1)))/
     &               sepret
      excess = taxin2 - taxin3
      tax = tax+.28*excess
      if (tax.le.0.) rate = 0.
      tax36 = 0.
      surtax = 0.
      taxinbk = (faster-toptab(itab-1))/sepret
      if(mod(itab,6).eq.4.or.mod(itab,6).eq.5) then
         short = (toptab(itab)-faster)/sepret
      else
         short = 0.
      endif
      along=toptab(itab)-faster
      if(data(70).gt.0..and.cglong.gt.0..and.taxin2.gt.top28) then
         if(along.eq.0) along=34000
      endif
      if(mod(itab,6).eq.5) then
         tax36 = .05*taxinbk
         surtax = 0.
      elseif(mod(itab,6).eq.0) then
         tax36 = .05*(faster-toptab(itab-2))/sepret
         surtax = .0360*taxinbk
      endif
      tax = blowup*tax
      surtax = blowup*surtax
      tax36 = blowup*tax36
      short = blowup*short
      if (tax.le.0.) rate = 0.
      return
      end
c
c   ****************************************************************************
c      TRA97
c   ****************************************************************************
c
      subroutine tax97 (taxinc,sepret,nfile,rate,tax,ltg,lawyr)
      common /tab97/ ibeg(3),toptab(18),tmrtab(18)
      common /psubr/ xndx, apars(49)
      common/newshr/comnew(255)
      real ltg,ltgtax
      taxin9 = max(0.,taxinc-ltg)
      xnd = 1.
      if (lawyr.eq.1998) xnd = 1.0275
      if (lawyr.eq.1999) xnd = 1.045
      if (lawyr.gt.1999) xnd = 1.045*1.03**(lawyr-1999)
      itab = ibeg(nfile)
      acc = 0.
      faster = taxin9*sepret
10    itab = itab+1
      if (faster.le.xnd*toptab(itab)) goto 200
      rate = tmrtab(itab)
      acc = acc+rate*xnd*(toptab(itab)-toptab(itab-1))
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acc+rate*(faster-xnd*toptab(itab-1)))/sepret
c
c  if rate eq .15, then taxin9 is below the 15% bracket
c
      ltgtax = 0.
      if(itab.eq.2.or.itab.eq.8.or.itab.eq.14) then
         brack15 = xnd*toptab(itab)
         if (taxinc.le.brack15/sepret) ltgtax = .1*min(taxinc,ltg)
         if (taxinc.gt.brack15/sepret)
     *    ltgtax =.1*(brack15/sepret-taxin9)+.2*(taxinc-brack15/sepret)
      else
         ltgtax = .2*ltg
      endif
      tax = tax+ltgtax
c
      return
      end
c
c   ****************************************************************************
c    Estate Tax Imputation = comnew(201)
c   ****************************************************************************
c      combined estate and gift taxes imputed to capital income over
c      $30,000  only for those 65 and over
c      1985=6.422, 1986=6.658, 1987=7.493, 1988=7.594, 1989=8.745
c      1990=11.500, 1991=11.138, 1992=11.143, 1993=12.577, 1994=15.225
c      NOTE this module is calibrated only for actual year data 1985-94
c
      subroutine estate(data,lawyr)
      common /newshr/ comnew(255)
      dimension data(255),factor(1985:1994)
      real muni,int
      data factor /0.18778,0.14226,0.20178,0.19880,0.19890,
     *             0.12190,0.11285,0.12272,0.13201,0.15536/
c
      if (lawyr.lt.1985.or.lawyr.gt.1994) then
         comnew(201) = 0.
         return
      endif
      int = data(14)
      rent = data(73)
      royal = data(74)
      div = data(12)
      muni = data(41)
      gains = data(68)+data(70)+data(18)+data(19)
      trust = data(77)
      part = data(75)
      scorp = data(79)
      capinc = div+muni+gains+trust+part+scorp+int+rent+royal
      egtax = 0.
      if (capinc.ge.30000.) egtax = factor(lawyr)*(capinc-30000.)
      if (data(09).eq.0.) egtax = 0.
      comnew(201) = egtax
      return
      end
c
c   *******************************************************************
c    Corporate Tax Imputation  (comnew202 is the imputed CIT)
c   *******************************************************************
c
c      based on the Feldstein/Jung algorithm
c      AT THIS TIME, tested only 1985 and 1991
c      x1 to x4 have been recalculated by Dan Feenberg from 1985-1994
c      x1 (not used) reduction in dividends caused by CIT, per $ of dvds
c      x2 (not used) reduction in retained earnings per dollar of dvds
c      x3  additional corporate tax liability per $ of real int inc
c      x4  additional corporate tax liability per $ of dividends and ren
c      expect (not used) is the avrg inflation rate over the prior 5 yrs
c      Actual CIT in billions, Fiscal year
c        1985=61.33, 1986=63.14, 1987=83.93, 1988=94.51, 1989=103.3
c        1990=93.51, 1991=98.09, 1992=100.3, 1993=117.5, 1994=140.4
c
      subroutine cit(data,lawyr)
      common /newshr/ comnew(255)
      common /misc/ inreal,x1,x2
      dimension data(255),x(4,1985:1994)
      dimension expect(1985:1994),rint(1985:1994),pint(1985:1994)
      real inreal,intnet
c
c  x1,x2,x3,x4 for 1985 to 1994
c
      data x / 0.491, 0.226, 0.127, 0.605,
     6         0.449, 0.206, 0.150, 0.601,
     7         0.573, 0.394, 0.171, 0.804,
     8         0.571, 0.393, 0.167, 0.830,
     9         0.466, 0.321, 0.149, 0.640,
     *         0.411, 0.283, 0.146, 0.602,
     1         0.350, 0.240, 0.602, 0.338,
     2         0.343, 0.236, 0.117, 0.386,
     3         0.339, 0.233, 0.121, 0.397,
     4         0.397, 0.273, 0.130, 0.436/
      data expect / 5.48, 3.81, 3.32, 3.50, 3.60,
     *              3.97, 4.44, 4.31, 4.08, 3.63/
      data rint / 6.22, 5.72, 5.89, 6.08, 6.18,
     *              6.24, 5.97, 5.64, 5.34, 5.86/
      data pint /12.57,13.34,13.28,13.30,13.42,
     *             13.32,13.17,12.92,12.79,12.77/
c
      if (lawyr.lt.1985.or.lawyr.gt.1994) then
         comnew(202) = 0.
         return
      endif
      recrat = (rint(lawyr)-expect(lawyr))/rint(lawyr)
      payrat = (pint(lawyr)-expect(lawyr))/pint(lawyr)
      recint = data(14)+data(41)
      payint = data(56)+data(57)
      intnet = recint-payint
c
c   net real interest calculation ala Jun/Feldstein
c
      recvd = recrat*recint/(.82)
      payed = payrat*payint/(.82)
      inreal = recvd-payed
c
      div = data(12)
      x1 = x(1,lawyr)
      x2 = x(2,lawyr)
      x3 = x(3,lawyr)
      x4 = x(4,lawyr)
c
c  Retax is picked up from the CEX (data160) for non-itemizers
c
      retax = data(51)
      deduc = data(48)+data(49)+data(50)+data(51)+data(52)+
     *        data(53)+data(54)+data(55)+data(56)+data(57)+
     *        data(58)+data(59)+data(60)+data(61)+data(63)+
     *        data(65)+data(66)
      if (deduc.lt.2000..and.data(51).eq.0.) retax = data(160)
      tax3 = x3*div
      tax4 = x4*(intnet+0.8407*retax)
      citax = tax3+tax4
      comnew(202) = citax
c
      return
      end
c
c   ****************************************************************************
c    Functions
c   ****************************************************************************
c
c  twn returns upper bound, lower bound or actual value ("a")
c  if actual value falls between the two bounds
c
      function twn(a,amin,amax)
      if (amin.gt.amax) write(6,100) amin,amax
100   format(' Error in TWN',3G12.5)
      twn = max(amin,min(amax,a))
      return
      end
c
c    this function rounds down to next lowest $50
c
      real function trunc(value,modder)
      real value,modder
      trunc = value-mod(value,modder)
      return
      end
c
c     This function returns appropriate values based on marital status.
c     First variable is MARITAL STATUS [data(02]
c     Second variable is value for filing as a SINGLE
c     Third variable is value for filing JOINTLY
c     Fourth variable is value for filing as HEAD of HOUSEHOLD
c     Fifth variable is value for filing MARRIED but SEPARATELY
c
      function filing(mstat,single,joint,hoh,separ)
      real single,joint,hoh,separ
      integer mstat
      filing = single
      if (mstat.eq.2.or.mstat.eq.5) filing = joint
      if (mstat.eq.4.or.mstat.eq.7) filing = hoh
      if (mstat.eq.3.or.mstat.eq.6) filing = separ
      return
      end
c
c  Takes any real argument and returns a uniform 0,1 random number.
c
      function ran2(x)
      integer*2 j(2)
      equivalence (a,j)
      a = x*123.456
      i = iabs(mod(j(1)*j(2),32768))
      ran2=mod(i*(i+1),32768)/32768.
      return
      end
c
c     In(lawyr,year1,year2) returns a value of .true. if the year
c     Contained in LAWYR is between year1 and year2, INCLUSIVE.
c     Year1 must be smaller than year2.
c
      logical function in(lawyr,year1,year2)
      integer year1,year2,lawyr
      in = .false.
      if (lawyr.ge.year1.and.lawyr.le.year2) in = .true.
      return
      end
c
c  This function randomly assigns each taxpayer with AGI greater 200k
c  to a state.  Taxpayers are assigned to states based on each state's
c  share of US taxpayers with AGI greater than 200k, as reported in the
c  SOI Bulletin for the 1996 Tax Model year.
c
      function impstat96(data)
      dimension data(255),ipop(0:55)
      data   totpop/1481134./
      data ipop/0,
     &15928, 2671, 20315, 7537, 204268,23711,40009,3958, 5501, 90967,
     139909, 4688, 4073,  82886,23684, 9612, 11731,13294,16315,4029,
     233845, 51250,47620, 27109,7105,  22903,2457, 6449, 10197,6626,
     377366, 4979, 139569,32704,1989,  48964,10310,15626,62068,4794,
     413789, 2392, 24651, 95409,8524,  2305, 35572,30357,4251, 22970,
     51898,4*0/
      if(data(100).eq.0) then
         write(*,*) 'Seed for state imputation unvailable: (data100=0)'
         stop
      endif
      impstat96 = data(6)
      if(abs(data(15)).lt.200000.) return
      r = ran2(-data(100)+1e6)
      x = r*totpop
      pop = 0.
      do 5  i=1,51
         pop = pop + ipop (i)
         if(x.lt.pop) goto 99
5     continue
      write(*,*) 'error in stat200k',data(100),x,totpop
99    continue
      impstat96 = i
      return
      end
c
c   ****************************************************************************
c    Miscellaneous Subroutines
c   ****************************************************************************
c
c   This subroutine is necessary since V94, the table generator, uses
c   it to call nlaw, the federal law routine.
c
      subroutine newtax(data,lawyr)
      dimension data(255)
      real data
      call nlaw(data,lawyr)
      return
      end
c
c   These subroutines prevent error messages in some earlier programs
c
      subroutine behave
      return
      end
      subroutine setup
      return
      end
      subroutine setage
      return
      end
      subroutine lawus
      return
      end
c
c   ****************************************************************************
c     TAX TABLES AND TAX TABLE COMPUTATIONS
c   ****************************************************************************
c
c     Tax table lookup for 1977 and 1978
c
      subroutine tax77 (taxinc,sepret,nfile,rate,tax)
      common /tab77/  ibeg(3),iend(3),toptab(83),tmrtab(83),
     &                     acctab(83)
      ttax = 0.
      atab = 0.
      btab = 0.
      faster = taxinc*sepret
      itab = ibeg(nfile) - 1
10    itab = itab+1
      atab = toptab(itab)
      if (faster.le.atab) goto 200
      trate = tmrtab(itab)
      ttax = ttax+trate*(atab-btab)
      btab = atab
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (ttax+rate*(faster-btab))/sepret
      return
      end
c
c     Tax table lookup for 1979-1981
c
      subroutine tax79(taxinc,sepret,nfile,rate,tax,lawyr)
      common /tab79/  ibeg(3),toptab(52),tmrtab(52),acctab(53)
      integer lawyr
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret
      if (lawyr.eq.1981) then
         tax = .9875*tax
         rate = .9875*rate
      endif
      return
      end
c
c     Tax table lookup for 1982
c
      subroutine tax82(taxinc,sepret,nfile,rate,tax)
      common /tab82/  ibeg(3),toptab(43),tmrtab(43),acctab(44)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret
      return
      end
c
c     Tax table lookup for 1983
c
      subroutine tax83(taxinc,sepret,nfile,rate,tax)
      common /tab83/  ibeg(3),toptab(46),tmrtab(46),acctab(47)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/sepret
      return
      end
c
c     Tax table lookup for 1984-1986
c
      subroutine tax84(taxinc,sepret,nfile,rate,tax)
      common /tab84/  ibeg(3),toptab(49),tmrtab(49),acctab(50)
      common /psubr/ xndx, xnd(49)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.xndx*toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (xndx*acctab(itab)+rate*(faster-xndx*toptab(itab-1)))/
     &            sepret
      return
      end
c
c     Tax table lookup for 1987 incorporates 28% max rate on gains.
c
      subroutine tax87(taxinc,sepret,nfile,rate,tax,data)
      dimension data(255)
      common /tab87/  ibeg(3),toptab(18),tmrtab(18),acctab(19)
      common /psubr/ xndx, xnd(49)
      real cgflag
      itab = ibeg(nfile)
      ttab = toptab(itab+3)/sepret
      cglong = min(data(70),data(68)+data(70))
      cglong = max(cglong,0.)
c
      if (taxinc.ge.ttab.and.taxinc-cglong.le.ttab) then
c
c     Tax on income up to 28% bracket plus 28% of excess.
c
         rate = tmrtab(itab)
         t28 = (taxinc-ttab)
         tax = acctab(itab+4)/sepret+.28*t28
      else
c
c     Tax on non-cg income plus 28% of cg income.
c
         if (taxinc.lt.ttab) then
            faster = taxinc*sepret
            cgflag = 0.
         else
            faster = (taxinc-cglong)*sepret
            cgflag = 1.
         endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         goto 10
200      continue
         rate = tmrtab(itab)
         tax = (acctab(itab)+rate*(faster-toptab(itab-1)))/
     &               sepret
         if (tax.le.0.) rate = 0.
         tax = tax+.28*cglong*cgflag
      endif
      return
      end
c
c     Tax table lookup for 1988 to 1990
c
      subroutine tax88(taxinc,sepret,nfile,rate,tax)
      common /tab88/   ibeg(3),toptab(9),tmrtab(9),acctab(10)
      common /psubr/ xndx, xnd(49)
      faster = taxinc*sepret
      itab = ibeg(nfile)
10    itab = itab+1
      if (faster.le.xndx*toptab(itab)) goto 200
      goto 10
200   continue
      rate = tmrtab(itab)
      tax = (xndx*acctab(itab)+rate*(faster-xndx*toptab(itab-1)))/
     &            sepret
      if (tax.le.0.) rate = 0.
      return
      end
c
c     Tax table lookup for 1991 incorporates 28% max rate on gains.
c
      subroutine tax91(taxinc,sepret,nfile,rate,tax,data)
      dimension data(255)
      common /tab91/  ibeg(3),toptab(12),tmrtab(12),acctab(13)
      common /psubr/ xndx, xnd(49)
      common /newshr/ comnew(255)
      itab = ibeg(nfile)
      bot28 = toptab(itab+1)/sepret
      top28 = toptab(itab+2)/sepret
      acc = 0
c
c index to 1991 levels
c
      blowup = xndx/1.124
      cglong = min(data(70),data(68)+data(70))/blowup
      taxin2 = taxinc/blowup
      if(data(70).gt.0..and.cglong.gt.0..
     &               and.taxin2.gt.top28) then
        taxin3 = max(taxin2-cglong,bot28)
        faster = taxin3*sepret
      else
        taxin3 = taxin2
        faster = taxin3*sepret
      endif
10       itab = itab+1
         if (faster .le. toptab(itab)) goto 200
         acc = acc+tmrtab(itab)*(toptab(itab)-toptab(itab-1))
         goto 10
200      continue
      rate = tmrtab(itab)
      tax = (acc         +rate*(faster-toptab(itab-1)))/
     &               sepret
      excess = taxin2 - taxin3
      comnew(102) = excess
      tax = tax+.28*excess
      tax = tax*blowup
      if (tax.le.0.) rate = 0.
      return
      end
c
c  Tax table lookups for 1993 and 1994 are done in the main subroutine
c  Block data containing tax table information
c  Check second block77 and block79
c
      block data bl62
      common /tab62/ ibeg(3),toptab(77),tmrtab(77),acctab(78)
      data ibeg /1,26,51/
      data toptab /0.,2000.,4000.,6000.,8000.,10000.,
     &               12000.,14000.,16000.,18000.,20000.,
     &               22000.,26000.,32000.,38000.,
     &               44000.,50000.,60000.,70000.,80000.,
     &               90000.,100000.,150000.,200000.,1.e29,
     &        0.,4000.,8000.,12000.,16000.,20000.,24000.,
     &               28000.,32000.,36000.,
     &               40000.,44000.,52000.,64000.,76000.,88000.,
     &               100000.,120000.,140000.,160000.,180000.,200000.,
     &               300000.,400000.,1.e29,
     &        0.,2000.,4000.,6000.,8000.,10000.,12000.,
     &               14000.,16000.,18000.,20000.,22000.,24000.,
     &               28000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,
     &               100000.,150000.,200000.,
     &               300000.,1.e29/
      data tmrtab  / 0.,.2,.22,.26,.3,
     &                  .34,.38,.43,.47,.5 ,.53,
     &              .56,.59,.62,.65,.69,.72,.75,
     &              .78,.81,.84,.87,.89,.9 ,.91,
     &          0.,.2 ,.22,.26,.3 ,.34,
     &              .38,.43,.47,.5 ,.53,.56,
     &              .59,.62,.65,.69,.72,.75,
     &              .78,.81,.84,.87,.89,.9 ,.91,
     &          0.,.2 ,.21,.24,.26,.3 ,
     &              .32,.36,.39,.42,.43,.47,
     &              .49,.52,.54,.58,
     &              .62,.66,.68,.71,.74,.76,
     &              .8 ,.83,.87,.9 ,.91/
      data acctab /0.0,
     &                0.,400., 840.,1360.,1960.,2640.,
     &                  3400.,4260.,5200.,6200.,7260.,
     &                  8380.,10740.,14460.,18360.,22500.,
     &                  26820.,34320.,42120.,50220.,58620.,67320.,
     &                  111820.,156820,1.e29,
     &                0.,800.,1680.,2720.,3920.,5280.,6800.,
     &                  8520.,10400.,12400.,
     &                 14520.,16760.,21480.,28920.,36720.,45000.,
     &                 53640.,68640.,84240.,100440.,117240.,134640.,
     &                 223640.,313640.,1.e29,
     &                0.,400.,820.  ,1300.,1820.,2420.,3060.,
     &                  3780.,4560 .,5400.,6260.,7200.,8180.,
     &                 10260.,12420.,15900.,19620.,23580.,
     &                 30380.,37480.,44880.,52480.,
     &                 60480.,101980.,145480.,
     &                 235480.,1.e29/
      end
c
      block data bl64
      common /tab64/ ibeg(3),toptab(91),tmrtab(91),acctab(92)
      data ibeg /1,28,55/
      data toptab  /0.,500.,1000.,1500.,2000.,4000.,
     &                6000.,8000.,10000.,12000.,14000.,
     &                16000.,18000.,20000.,22000.,26000.,32000.,
     &                38000.,44000.,50000.,60000.,70000.,80000.,
     &                90000.,100000.,200000.,1.e29,
     &              0.,1000.,2000.,3000.,4000.,8000.,12000.,
     &               16000.,20000.,24000.,28000.,32000.,36000.,
     &               40000.,44000.,52000.,64000.,76000.,88000.,
     &               100000.,120000.,140000.,160000.,180000.,200000.,
     &               400000.,1.e29,
     &              0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,
     &               14000.,16000.,18000.,20000.,22000.,24000.,26000.,
     &               28000.,32000.,36000.,38000.,40000.,44000.,50000.,
     &               52000.,60000.,64000.,70000.,76000.,80000.,88000.,
     &               90000.,100000.,120000.,140000.,160000.,180000.,
     &               200000.,1.e29/
      data tmrtab /0.,.16,.165,.175,.18,.2,.235,.27,.305,
     &                 .34,.375,.41, .445,.475,.505,
     &                .535,.56,.585,.61,.635,.66,.685,.71,
     &                .735,.75,.765,.77,
     &              0.,.16,.165,.175,.18,.2,.235,.27,.305,.34,
     &                .375,.41,.445,.475,.505,.535,.56,
     &                .585,.61,.635,.66,.685,.71,.735,.75,
     &                .765,.77,
     &              0.,.16,.175,.19,.22,.23,.27,.29,
     &                .32,.34,.375,.39,.425,.435,.455,.47,
     &                .485,.515,.53,.54,.56,.585,.595,
     &                .61,.62,.635,.65,.66,.67,.69,.695,
     &                .71,.725,.74,.75,.755,.77/

      data acctab /0.0,
     &                0.,80., 162.5,250.,340.,740.,
     &                  1210.,1750.,2360.,3040.,3790.,
     &                  4610.,5500.,6450.,7460.,9600.,
     &                  12960.,16470.,20130.,23940.,30540.,37390.,
     &                  44490.,51840,59340.,135840.,1.e29,
     &                0.,160.,325.,500.,680.,1480.,2420.,
     &                  3500.,4720.,6080.,7580.,9220.,
     &                 11000.,12900.,14920.,19200.,25920.,32940.,
     &                 40260.,47880.,61080.,74780.,88980.,103680.,
     &                 118680.,271680.,1.e29,
     &                0.,160.,335.,715.,1155.,1615.,2155.,
     &                  2735.,3375.,4055.,4805.,5585.,6435.,
     &                  7305.,8215.,9155.,11095.,13155.,14215.,
     &                 15295.,17535.,21045.,22235.,
     &                 27115.,29595.,33405.,37305.,39945.,45305.,
     &                 46685.,53635.,67835.,82335.,97135.,112135.,
     &                 127235.,1.e29/
      end

c
      block data bl70
      common /tab70/ ibeg(3),toptab(86),tmrtab(86),acctab(87)
      data ibeg /1,27,53/
      data toptab  /0.,500.,1000.,1500.,2000.,
     &                4000.,6000.,8000.,10000.,12000.,14000.,16000.,
     &               18000.,20000.,22000.,
     &               26000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,100000.,1.e29,
     &          0.,1000.,2000.,3000.,4000.,8000.,12000.,16000.,20000.,
     &               24000.,28000.,32000.,36000.,40000.,44000.,52000.,
     &               64000.,76000.,88000.,100000.,120000.,140000.,
     &               160000.,180000.,200000.,1.e29,
     &          0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,14000.,
     &                16000.,18000.,20000.,22000.,24000.,26000.,
     &               28000.,32000.,36000.,38000.,40000.,44000.,
     &               50000.,52000.,64000.,70000.,76000.,80000.,
     &               88000.,100000.,120000.,140000.,160000.,180000.,
     &               1.e29/
      data tmrtab /0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,
     &                .36,.39,.42,.45,.48,.5,.53,.55,
     &                .58,.6,.62,.64,.66,.68,.69,.7,
     &             0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,
     &                .62,.64,.66,.68,.69,.7,
     &             0.,.14,.16,.18,.2,.22,.25,.27,
     &                .31,.32,.35,.36,.4,.41,.43,.45,
     &                .46,.48,.5,.52,.53,.55,.56,.58,.59,.61,
     &                .62,.63,.64,.66,.67,.68,.69,.7/

      data acctab /0.0,
     &                0.,70., 145.,225.,310.,690.,
     &                  1130.,1630.,2190.,2830.,3550.,
     &                  4330.,5170.,6070.,7030.,9030.,
     &                 12210.,15510.,18990.,22590.,28790.,35190.,
     &                 41790.,48590.,55490.,1.e29,
     &                0.,140.,290.,450.,620.,1380.,2260.,
     &                  3260.,4380.,5660.,7100.,8660.,
     &                 10340.,12140.,14060.,18060.,24420.,31020.,
     &                 37980.,45180.,57580.,70380.,83580.,97180.,
     &                 110980.,1.e29,
     &                0.,140.,300.,660.,1060.,1500.,2000.,
     &                  2540.,3160.,3800.,4500.,5220.,6020.,
     &                  6840.,7700.,8600.,10440.,12360.,13360.,
     &                 14400.,16520.,19820.,20940.,
     &                 27900.,31440.,35100.,37580.,42620.,50300.,
     &                 63500.,76900.,90500.,104300.,
     &                 1.e29/
      end
c
      block data bl74
      common /tab74/ ibeg(3),toptab(86),tmrtab(86),acctab(87)
      data ibeg /1,27,53/
      data toptab  /0.,500.,1000.,1500.,2000.,
     &                4000.,6000.,8000.,10000.,12000.,14000.,16000.,
     &               18000.,20000.,22000.,
     &               26000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,100000.,1.e29,
     &            0.,1000.,2000.,3000.,4000.,8000.,12000.,16000.,20000.,
     &               24000.,28000.,32000.,36000.,40000.,44000.,52000.,
     &               64000.,76000.,88000.,100000.,120000.,140000.,
     &               160000.,180000.,200000.,1.e29,
     &            0.,1000.,2000.,4000.,6000.,8000.,10000.,12000.,14000.,
     &                16000.,18000.,20000.,22000.,24000.,26000.,
     &               28000.,32000.,36000.,38000.,40000.,44000.,
     &               50000.,52000.,64000.,70000.,76000.,80000.,
     &               88000.,100000.,120000.,140000.,160000.,180000.,
     &               1.e29/
      data tmrtab /0.,.14,.15,.16,.17,.19,.21,.24,.25,.27,
     &                 .29,.31,.34,.36,.38,.4,.45,.5,
     &                 .55,.6,.62,.64,.66,.68,.69,.7,
     &           0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,
     &                .62,.64,.66,.68,.69,.7,
     &           0.,.14,.16,.18,.19,.22,.23,.25,.27,.28,
     &              .31,.32,.35,.36,.38,.41,.42,.45,.48,
     &              .51,.52,.55,.56,.58,.59,.61,.62,.63,.64,
     &              .66,.67,.68,.69,.7/
      data acctab /0.0,
     &                0.,70., 145.,225.,310.,690.,
     &                  1110.,1590.,2090.,2630.,3210.,
     &                  3830.,4510.,5230.,5990.,7590.,
     &                 10290.,13290.,16590.,20190.,26390.,32790.,
     &                 39390.,46190.,53090.,1.e29,
     &                0.,140.,290.,450.,620.,1380.,2260.,
     &                  3260.,4380.,5660.,7100.,8660.,
     &                 10340.,12140.,14060.,18060.,24420.,31020.,
     &                 37980.,45180.,57580.,70380.,83580.,97180.,
     &                 110980.,1.e29,
     &                0.,140.,300.,660.,1040.,1480.,1940.,
     &                  2440.,2980.,3540.,4160.,4800.,5500.,
     &                  6220.,6980.,7800.,9480.,11280.,12240.,
     &                 13260.,15340.,18640.,19760.,
     &                 26720.,30260.,33920.,36400.,41440.,49120.,
     &                 62320.,75720.,89320.,103120.,
     &                 1.e29/
c
      end
c
      block data bloc77
      common /tab77/ ibeg(3),iend(3),toptab(83),tmrtab(83),acctab(83)
      data ibeg /1,26,51/
      data iend /25,50,83/
      data toptab /500.,1000.,1500.,2000.,4000.,6000.,8000.,
     &               10000.,12000.,14000.,16000.,18000.,20000.,
     &               22000.,26000.,32000.,38000.,44000.,50000.,
     &               60000.,70000.,80000.,90000.,100000.,1.e29,
     &               1000.,2000.,3000.,4000.,8000.,12000.,16000.,
     &               20000.,24000.,28000.,32000.,36000.,40000.,
     &               44000.,52000.,64000.,76000.,88000.,100000.,
     &               120000.,140000.,160000.,180000.,200000.,
     &               1.e29,1000.,2000.,4000.,6000.,8000.,10000.,
     &               12000.,14000.,16000.,18000.,20000.,22000.,
     &               24000.,26000.,28000.,32000.,36000.,38000.,
     &               40000.,44000.,50000.,52000.,64000.,70000.,
     &               76000.,80000.,88000.,100000.,120000.,
     &               140000.,160000.,180000.,1.e29/
      data tmrtab/0.14,0.15,0.16,0.17,0.19,0.21,0.24,0.25,0.27,0.29,
     *0.31,0.34,0.36,0.38,0.40,0.45,0.50,0.55,0.60,0.62,0.64,0.66,0.68,
     *0.69,0.70,
     *0.14,0.15,0.16,0.17,0.19,0.22,0.25,0.28,0.32,0.36,0.39,0.42,0.45,
     *0.48,0.50,0.53,0.55,0.58,0.60,0.62,0.64,0.66,0.68,0.69,0.70,
     *0.14,0.16,0.18,0.19,0.22,0.23,0.25,0.27,0.28,0.31,0.32,0.35,0.36,
     *0.38,0.41,0.42,0.45,0.48,0.51,0.52,0.55,0.56,0.58,0.59,0.61,0.62,
     *0.63,0.64,0.66,0.67,0.68,0.69,0.70/
      data acctab/0.,70.,145.,225.,310.,690.,1110.,1590.,2090.,2630.,
     *3210.,3830.,4510.,5230.,5990.,7590.,10290.,13290.,16590.,20190.,
     *26390.,32790.,39390.,46190.,53090.,
     *0.,140.,290.,450.,620.,1380.,2260.,3260.,4380.,5660.,7100.,8660.,
     *10340.,12140.,14060.,18060.,24420.,31020.,37980.,45180.,57580.,
     *70380.,83580.,97180.,110980.,
     *0.,140.,300.,660.,1040.,1480.,1940.,2440.,2980.,3540.,4160.,4800.,
     *5500.,6220.,6980.,7800.,9480.,11280.,12240.,13260.,15340.,18640.,
     *19760.,26720.,30260.,33920.,36400.,41440.,49120.,62320.,75720.,
     *89320.,103120./
c
      end
c
      block data bloc79
      common /tab79/   ibeg(3),toptab(52),tmrtab(52),acctab(53)
      data ibeg /35,1,18/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,109400.,162400.,215400.,1.e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,81800.,108300.,161300.,1.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,55300.,81800.,108300.,1.e29/
      data tmrtab   /
     1 2*0.,.14,.16,.18,.21,.24,.28,.32,.37,.43,.49,.54,.59,.64,.68,.7,
     2 2*.0,.14,.16,.18,.22,.24,.26,.31,.36,.42,.46,.54,.59,.63,.68,.70,
     3 2*0.,.14,.16,.18,.19,.21,.24,.26,.30,.34,.39,.44,.49,.55,.63,
     4 .68,.70/
      data acctab   /0.0,
     1 2*0.,294.,630.,1404.,2265.,3273.,4505.,6201.,8162.,12720.,
     2 19678.,33502.,47544.,81464.,117504.,999.e29,
     3 2*0.,294.,630.,1026.,1708.,2476.,3308.,4951.,6859.,9085.,13961.,
     4 22547.,35055.,51750.,87790.,999.e29 ,
     5 2*0.,154.,314.,692.,1072.,1555.,2059.,2605.,3565.,5367.,
     6 7434.,9766.,13392.,20982.,37677.,55697.,999.e29/
c
      end
c
      block data bl77
      common /law6077/ ibeg(3),toptab(89),tmrtab(89),acctab(90)
      data ibeg /1,28,55/
      data toptab /0.,2200.,2700.,3200.,3700.,
     &                4200.,6200.,8200.,10200.,12200.,14200.,16200.,
     &               18200.,20200.,22200.,
     &               24200.,28200.,34200.,40200.,46200.,
     &               52200.,62200.,72200.,82200.,92200.,
     &               102200,1.e29,
     &          0.,3200.,4200.,5200.,6200.,7200.,11200.,15200.,19200.,
     &               23200.,27200.,31200.,35200.,39200.,43200.,47200.,
     &               55200.,67200.,79200.,91200.,103200.,123200.,
     &               143200.,163200.,183200.,203200.,1.e29,
     &          0.,2200.,3200.,4200.,6200.,8200.,10200.,12200.,14200.,
     &                16200.,18200.,20200.,22200.,24200.,26200.,
     &               28200.,30200.,34200.,38200.,40200.,
     &               42200.,46200.,52200.,54200.,66200.,72200.,
     &               78200.,82200.,90200.,102200.,122200.,142200.,
     &               162200.,182200.,1.e29/
      data tmrtab /2*0.,.14,.15,.16,.17,.19,.21,.24,.25,.27,
     &                .29,.31,.34,.36,.38,.4,.45,.5,
     &                .55,.6,.62,.64,.66,.68,.69,.7,
     &              2*0.,.14,.15,.16,.17,.19,.22,.25,.28,.32,.36,
     &                .39,.42,.45,.48,.5,.53,.55,.58,.6,
     &                .62,.64,.66,.68,.69,.7,
     &              2*0.,.14,.16,.18,.19,.22,.23,.25,.27,.28,
     &                   .31,.32,.35,.36,.38,.41,.42,.45,.48,
     &                  .51,.52,.55,.56,.58,.59,.61,.62,.63,.64,
     &                  .66,.67,.68,.69,.7/
      data acctab /0.0,
     &               2*0.,70., 145.,225.,310.,690.,
     &                  1110.,1590.,2090.,2630.,3210.,
     &                  3830.,4510.,5230.,5990.,7590.,
     &                 10290.,13290.,16590.,20190.,26390.,32790.,
     &                 39390.,46190.,53090.,1.e29,
     &               2*0.,140.,290.,450.,620.,1380.,2260.,
     &                  3260.,4380.,5660.,7100.,8660.,
     &                 10340.,12140.,14060.,18060.,24420.,31020.,
     &                 37980.,45180.,57580.,70380.,83580.,97180.,
     &                 110980.,1.e29,
     &               2*0.,140.,300.,660.,1040.,1480.,1940.,
     &                  2440.,2980.,3540.,4160.,4800.,5500.,
     &                  6220.,6980.,7800.,9480.,11280.,12240.,
     &                 13260.,15340.,18640.,19760.,
     &                 26720.,30260.,33920.,36400.,41440.,49120.,
     &                 62320.,75720.,89320.,103120.,
     &                 1.e29/
c
      end
c
      block data bl79
      common /law6079/ ibeg(3),toptab(52),tmrtab(52),acctab(53)
      data ibeg /1,19,36/
      data toptab /0.,2300.,3400.,4400.,6500.,8500.,
     &                10800.,12900.,15000.,18200.,23500.,
     &                28800.,34100.,41500.,55300.,81800.,108300.,
     &               1.e29,
     &             0.,3400.,5500.,7600.,11900.,16000.,20200.,
     &               24600.,29900.,35200.,45800.,60000.,85600.,
     &               109400.,162400.,215400.,1.e29,
     &             0.,2300.,4400.,6500.,8700.,11800.,15000.,18200.,
     &              23500.,28800.,34100.,44700.,
     &               60600.,81800.,108300.,161300.,1.e29/
      data tmrtab /2*0.,.14,.16,.18,.19,.21,.24,.26,
     &                .30,.34,.39,.44,.49,.55,
     &                .63,.68,.7,
     &              2*0.,.14,.16,.18,.21,.24,.28,.32,.37,
     &                .43,.49,.54,.59,.64,.68,.7,
     &              2*0.,.14,.16,.18,.22,.24,.26,
     &                .31,.36,.42,.46, .54,.59,.63,.68,.7/
      data acctab /0.0,
     &               2*0.,154., 314.,692.,1072.,1555.,
     &                   2059.,2605.,3565.,5367.,7434.,
     &                   9766.,13392.,20982.,37677.,55697., 1.e29,
     &               2*0.,294.,630.,1404.,2265.,3273.,4505.,
     &                   6201.,8162.,12720.,19678.,33502.,
     &                   47544.,81464.,117504., 1.e29,
     &               2*0.,294.,630.,1026.,1708.,2476.,3308.,
     &                   4951.,6859.,9085.,13961.,22547.,35055.,
     &                  51750.,87790., 1.e29/
c
      end
c
      block data bloc82
      common /tab82/  ibeg(3),toptab(43),tmrtab(43),acctab(44)
      data ibeg /29,1,15/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,1.e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,1.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,1.e29/
      data tmrtab   /
     1 2*0.,.12,.14,.16,.19,.22,.25,.29,.33,.39,.44,.49,.50,
     2 2*0.,.12,.14,.16,.20,.22,.23,.28,.32,.38,.41,.49,.50,
     3 2*0.,.12,.14,.16,.17,.19,.22,.23,.27,.31,.35,.40,.44,.50/
      data acctab   /0.0,
     1 2*0.,252.,546.,1234.,2013.,2937.,4037.,5574.,7323.,11457.,17705.,
     2 30249.,999.e29,
     3 2*0.,252.,546.,898.,1518.,2222.,2958.,4442.,6138.,8152.,12498.,
     4 20289.,999.e29,
     5 2*0.,132.,272.,608.,948.,1385.,1847.,2330.,3194.,4837.,6692.,
     6 8812.,12068.,999.e29/
c
      end
c
      block data bloc83
      common /tab83/ ibeg(3),toptab(46),tmrtab(46),acctab(47)
      data ibeg /31,1,16/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,109400.,.999e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,81800.,999.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,55300.,999.e29/
      data tmrtab /
     1 2*0.,.11,.13,.15,.17,.19,.23,.26,.30,.35,.40,.44,.48,.5,
     2 2*0.,.11,.13,.15,.18,.19,.21,.25,.29,.34,.37,.44,.48,.50,
     3 2*0.,.11,.13,.15,.15,.17,.19,.21,.24,.28,.32,.36,.40,.45,.50/
      data acctab /0.0,
     1 2*0.,231.,504.,1149.,1846.,2644.,3656.,5034.,6624.,10334.,16014.,
     2 27278.,38702.,999.e29,
     3 2*0.,231.,504.,834.,1392.,2000.,2672.,3997.,5534.,7336.,11258.,
     4 18254.,28430.,999.e29,
     5 2*0.,121.,251.,566.,866.,1257.,1656.,2097.,2865.,4349.,6045.,
     6 7953.,10913.,17123.,999.e29/
c
      end
c
      block data bloc84
      common /tab84/ ibeg(3),toptab(49),tmrtab(49),acctab(50)
      data ibeg /33,1,17/
      data toptab /
     1 .0,3400.,5500.,7600.,11900.,16000.,20200.,24600.,29900.,35200.,
     2 45800.,60000.,85600.,109400.,162400.,1.e29,
     3 .0,2300.,4400.,6500.,8700.,11800.,15000.,18200.,23500.,
     4 28800.,34100.,44700.,60600.,81800.,108300.,1.e29,
     5 .0,2300.,3400.,4400.,6500.,8500.,10800.,12900.,15000.,18200.,
     6 23500.,28800.,34100.,41500.,55300.,81800.,1.e29/
      data tmrtab   /
     1 2*0.,.11,.12,.14,.16,.18,.22,.25,.28,.33,.38,.42,.45,
     $ 0.49,0.50,
     2 2*0.,.11,.12,.14,.17,.18,.20,.24,.28,.32,.35,.42,.45,
     $ 0.48,0.50,
     3 2*0.,.11,.12,.14,.15,.16,.18,.20,.23,.26,.30,.34,.38,.42,
     $ 0.48,0.50/
      data acctab   /0.0,
     1 2*0.,231.,483.,1085.,1741.,2497.,3465.,4790.,6274.,9772.,15168.,
     2 25920.,36630.,62600.,1.e29,
     3 2*0.,231.,483.,791.,1318.,1894.,2534.,3806.,5290.,6986.,10696.,
     4 17374.,26914.,39634.,1.e29,
     5 2*0.,121.,241.,535.,835.,1203.,1581.,2001.,2737.,4115.,5705.,
     6 7507.,10319.,16115.,28835.,1.e29/
c
      end
c
      block data bloc87
      common /tab87/ ibeg(3),toptab(18),tmrtab(18),acctab(19)
      data ibeg /13,1,7/
      data toptab /
     1 0.,3000.,28000.,45000.,90000.,1.e29,
     3 0.,2500.,23000.,38000.,80000.,1.e29,
     5 0.,1800.,16800.,27000.,54000.,1.e29/
      data tmrtab /
     1 0.,.11,.15,.28,.35,.385,
     2 0.,.11,.15,.28,.35,.385,
     3 0.,.11,.15,.28,.35,.385/
      data acctab /0.0,
     1 0.,330,4080.,8840.,24590.,1.e29,
     3 0.,275,3350.,7550.,22250.,1.e29,
     5 0.,198,2448.,5304.,14754.,1.e29/
c
      end
c
      block data bloc88
      common /tab88/ ibeg(3),toptab(9),tmrtab(9),acctab(10)
      data ibeg /7,1,4/
      data toptab /
     1 0.,29750.,1.e29,
     3 0.,23900.,1.e29,
     5 0.,17850.,1.e29/
      data tmrtab /
     1 0.,.15,.28,
     2 0.,.15,.28,
     3 0.,.15,.28/
      data acctab /0.0,
     1 0.,4462.5,1.e29,
     3 0.,3585.,1.e29,
     5 0.,2677.5,1.e29/
c
      end
c
      block data bloc91
      common /tab91/  ibeg(3),toptab(12),tmrtab(12),acctab(13)
      data ibeg /9,1,5/
      data toptab /
     1 0.,34000.,82150.,1.e29,
     2 0.,27300.,70450.,1.e29,
     3 0.,20350.,49300.,1.e29/
      data tmrtab   /
     1 0.,.15,.28,.31,
     2 0.,.15,.28,.31,
     3 0.,.15,.28,.31/
      data acctab   /0.0,
     1 0.,5100,18582,1.e29,
     2 0.,4095.,16177,1.e29,
     3 0.,3052.5,11158.5,1.e29/
c
      end
c
c     Tax table lookup Clinton 17 Feb 1993 plan
c     This table is used only for 1993, because some brackets are
c     indexed and some are not.
c
      block data bloc93
      common /tab93/ ibeg(3),toptab(18),tmrtab(18),acctab(19)
      data ibeg /13,1,7/
      data toptab  /
     1 0.,36900.,89150.,140000.,250000.,1.e29,
     2 0.,29600.,76400.,127500.,250000.,1.e29,
     3 0.,22100.,53500.,115000.,250000.,1.e29/
      data tmrtab /
     1 0.,.15,.28,.31,.36,.396,
     2 0.,.15,.28,.31,.36,.396,
     3 0.,.15,.28,.31,.36,.396/
      data acctab /0.0,
     1 0.,5100.,18582.,32775.,68962.,1.e29,
     2 0.,4095.,16177.,26914.,71326.,1.e29,
     3 0.,3052.5,11158.5,19670.,74280.,1.e29/
c
      end
c
      block data bloc94
      common /tab94/ ibeg(3),toptab(18),tmrtab(18)
      data ibeg /13,1,7/
      data toptab /
     1 0.,38000.,91850.,140000.,250000.,1.e29,
     2 0.,30500.,78700.,127500.,250000.,1.e29,
     3 0.,22750.,55100.,115000.,250000.,1.e29/
      data tmrtab /
     1 0.,.15,.28,.31,.36,.396,
     2 0.,.15,.28,.31,.36,.396,
     3 0.,.15,.28,.31,.36,.396/
c
      end
c
c  tax brackets for 1997 and beyond
c
      block data bloc97
      common /tab97/ ibeg(3),toptab(18),tmrtab(18)
      data ibeg /13,1,7/
      data toptab /
     1 0.,41200.,99600.,151750.,271050.,1.e29,
     2 0.,33050.,85350.,138200.,271050.,1.e29,
     3 0.,24650.,59750.,124650.,271050.,1.e29/
      data tmrtab /
     1 0.,.15,.28,.31,.36,.396,
     2 0.,.15,.28,.31,.36,.396,
     3 0.,.15,.28,.31,.36,.396/
c
      end
