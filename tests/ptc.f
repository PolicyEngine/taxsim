c The CSV driver cannot supply d(222). Call nlaw directly.
      program testptc
      implicit none
      integer n,i,year
      parameter (n=25)
      double precision d(255),c(255),opts(0:100),params(13)
      double precision cases(7,n),tax,rate,credit,slope,flag
      logical isexe,agevars,depvars,ispuf
      common /newshr/ c
      common /psubr/ params,opts
      common /comexe/ isexe,agevars,depvars,ispuf
c Year, status, state, wages, premium, credit, marginal percentage.
c Form 8962 uses the previous year's poverty line. At each kink
c use the right derivative of income times the applicable figure.
      data cases /
     & 2014,1,44,12000, 5000,4760,      2,
     & 2014,1,44,12000,  240,   0,      0,
     & 2014,1,44,12000,  100,   0,      0,
     & 2014,6,44,12000, 5000,   0,      0,
     & 2014,1,44,12000,   -1,   0,      0,
     & 2014,1,44,11489, 5000,   0,      0,
c 200% of FPL for a single filer and an Alaska couple.
     & 2014,1,44,22980, 5000,3552.26d0,13.3d0,
     & 2017,2, 2,40040, 5000,2425.428d0,13.55d0,
     & 2020,1,44,52458,10000,   0,      0,
c IRC 36B(b)(3)(A)(iii). 125%, 150%, 200%, 250%, 500% of FPL.
     & 2021,1,44,15950, 5000,5000,      0,
     & 2021,1,44,19140, 5000,5000,      6,
     & 2022,1,44,25760, 5000,4484.8d0, 10,
     & 2023,1,44,33975, 5000,3641,     14,
     & 2023,1,44,67950,10000,4224.25d0, 8.5d0,
c 300% and 350% of FPL. At 350%, 7.25% + 3.5 * 2.5% = 16%.
     & 2024,1,44,43740, 5000,2375.6d0, 13.5d0,
     & 2024,1,44,51030, 5000,1300.325d0,16,
     & 2024,1,44,51030, 3000,   0,      0,
     & 2024,3,44,51030, 5000,   0,      0,
     & 2024,1,44,51030,   -1,   0,      0,
c 400% and 500% of FPL in 2025, then 500% in 2026.
     & 2025,1,44,60240,10000,4879.6d0,  8.5d0,
     & 2025,1,44,75300,10000,3599.5d0,  8.5d0,
     & 2026,1,44,78250,10000,   0,      0,
     & 2026,1,44,31300, 5000,2934.2d0, 13.96d0,
c 200% of FPL in Alaska and Hawaii (Form 8962 tables 1-2, 1-3).
     & 2025,1, 2,37620, 5000,4247.6d0, 10,
     & 2024,1,12,33540, 5000,4329.2d0, 10/
      isexe=.false.
      agevars=.false.
      depvars=.false.
      ispuf=.true.
      opts=0
      do i=1,n
         year=int(cases(1,i))
         d=0
         d(2)=cases(2,i)
         d(3)=1
         if(d(2).eq.3.or.d(2).eq.6) d(3)=2
         d(6)=cases(3,i)
         d(7)=1
         if(d(2).eq.2) d(7)=2
         d(11)=cases(4,i)
         d(85)=d(11)
         d(96)=-1
         d(101)=year
         d(103)=year
         d(205)=40
         call nlaw(d,year)
         if(any(c(191:193).ne.0d0)) then
            print *, 'Zero premium, case',i,c(191:193)
            stop 1
         endif
         tax=c(1)
         rate=c(72)
         d(222)=cases(5,i)
         credit=cases(6,i)
         slope=cases(7,i)
         flag=0
         if(credit.gt.0d0) flag=1
         call nlaw(d,year)
         if(abs(c(191)-credit).gt.1d-7.or.c(192).ne.flag.or.
     &      abs(c(193)-slope).gt.1d-7.or.
     &      abs(tax-c(1)-credit).gt.1d-7.or.
     &      abs(c(72)-rate-slope).gt.1d-7) then
            print *, 'PTC case',i,' expected',credit,flag,slope
            print *, 'Actual',c(191:193),tax-c(1),c(72)-rate
            stop 1
         endif
c 2021 unemployment compensation fixes line 5 at 133% even when
c the added income takes the household above 400% of poverty.
         if(year.eq.2021) then
            d(82)=40000d0
            call nlaw(d,year)
            if(c(191).ne.d(222).or.c(193).ne.0d0) stop 2
         endif
      enddo
      end
