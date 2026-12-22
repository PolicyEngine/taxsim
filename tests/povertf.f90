! Kentucky uses 2016 under option 88. Test 2026 directly as well.
! gfortran -fdefault-real-8 -fdefault-double-8 -fcheck=bounds tests/povertf.f90 src/povertf.for -o build/test-povertf
program test_povertf
  implicit none
  double precision, external :: povertf
  integer :: year, people
  double precision :: actual
  logical :: projecting
  common /projection_test/ projecting

  ! HHS annual guidelines for the contiguous states and DC, households of 1-10.
  ! https://aspe.hhs.gov/POVERTY/figures-fed-reg.shtml
  ! 77 FR 4034 (2012) through Federal Register document 2026-00755.
  ! Sizes 9 and 10 use each notice's increment above eight persons.
  integer, parameter :: hhs(10, 2012:2026) = reshape([ &
    11170, 15130, 19090, 23050, 27010, 30970, 34930, 38890, 42850, &
    46810, & ! 2012
    11490, 15510, 19530, 23550, 27570, 31590, 35610, 39630, 43650, &
    47670, & ! 2013
    11670, 15730, 19790, 23850, 27910, 31970, 36030, 40090, 44150, &
    48210, & ! 2014
    11770, 15930, 20090, 24250, 28410, 32570, 36730, 40890, 45050, &
    49210, & ! 2015
    11880, 16020, 20160, 24300, 28440, 32580, 36730, 40890, 45050, 49210, & ! 2016
    12060, 16240, 20420, 24600, 28780, 32960, 37140, 41320, 45500, 49680, & ! 2017
    12140, 16460, 20780, 25100, 29420, 33740, 38060, 42380, 46700, 51020, & ! 2018
    12490, 16910, 21330, 25750, 30170, 34590, 39010, 43430, 47850, 52270, & ! 2019
    12760, 17240, 21720, 26200, 30680, 35160, 39640, 44120, 48600, 53080, & ! 2020
    12880, 17420, 21960, 26500, 31040, 35580, 40120, 44660, 49200, 53740, & ! 2021
    13590, 18310, 23030, 27750, 32470, 37190, 41910, 46630, 51350, 56070, & ! 2022
    14580, 19720, 24860, 30000, 35140, 40280, 45420, 50560, 55700, 60840, & ! 2023
    15060, 20440, 25820, 31200, 36580, 41960, 47340, 52720, 58100, 63480, & ! 2024
    15650, 21150, 26650, 32150, 37650, 43150, 48650, 54150, 59650, 65150, & ! 2025
    15960, 21640, 27320, 33000, 38680, 44360, 50040, 55720, 61400, 67080  & ! 2026
  ], [10, 15])

  projecting = .false.
  do year = lbound(hhs, 2), ubound(hhs, 2)
    do people = 1, size(hhs, 1)
      actual = povertf(year, people - 1)
      if (actual /= hhs(people, year)) then
        print *, 'Year, persons, expected, got', year, people, hhs(people, year), actual
        error stop 'HHS guideline'
      end if
    end do
  end do

  ! TAXSIM projects the last published amount at 3% annually (src/misc.for).
  projecting = .true.
  if (abs(povertf(2027, 0) - 16438.80d0) > 1d-6) error stop '2027 projection'
  if (abs(povertf(2028, 9) - 71165.172d0) > 1d-6) error stop '2028 projection'
end program

! Use a non-unit base so the projection must divide by the 2026 index.
double precision function xndxa(law)
  implicit none
  integer :: law
  logical :: projecting
  common /projection_test/ projecting
  if (.not. projecting .or. law < 2026) error stop 'unexpected projection'
  xndxa = 100d0 * 1.03d0**(law - 2026)
end function
