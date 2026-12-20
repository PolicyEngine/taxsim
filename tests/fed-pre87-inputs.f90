! The CSV driver supplies only d(56) and mirrors d(12) into d(176).
! Exercise the PUF field and split dividends directly through nlaw.
program test_pre87_inputs
  implicit none
  double precision :: d(255), c(255), params(13), extnd(0:100)
  double precision :: original(255), control(255)
  logical :: isexe, agevars, depvars, ispuf
  integer :: year
  common /psubr/ params, extnd
  common /newshr/ c
  common /comexe/ isexe, agevars, depvars, ispuf

  isexe = .false.
  agevars = .false.
  depvars = .false.
  ispuf = .true.
  d = 0d0
  d(2:3) = 1
  d(7) = 1
  d(11) = 30000
  d(85) = d(11)
  d(96) = -1
  d(205) = 40
  do year = 1960, 2026
    d(101) = year
    d(103) = year
    d(12) = 0
    d(176:177) = 0
    extnd(49) = 0
    call nlaw(d, year)
    control = c

    d(12) = 5000
    d(176:177) = [2000, 3000]
    original = d
    extnd(49) = 12
    call nlaw(d, year)
    if (any(d /= original)) error stop "nlaw changed caller inputs"
    if (any(c(1:2) /= control(1:2))) error stop "split dividends included"
    call nlaw_salt(d, year, 0d0)
    if (any(d /= original)) error stop "nlaw_salt changed caller inputs"
    if (any(c(1:2) /= control(1:2))) error stop "split dividends on repeat"
    extnd(49) = 0
    call nlaw(d, year)
    if (c(2) <= control(2)) error stop "dividends missing with option off"
  end do

  ! In 1979 the ordinary part alone can disqualify an EIC filer.
  d(2) = 4
  d(8) = 1
  d(11) = 5500
  d(85) = d(11)
  d(101) = 1979
  d(103) = 1979
  d(13) = 100
  d(176:177) = [0, 5000]
  original = d
  extnd(49) = 12
  call nlaw(d, 1979)
  if (c(2) /= 5500 .or. c(59) /= 500) error stop "1979 EIC exclusion"
  if (any(d /= original)) error stop "1979 dividend restore"
  extnd(49) = 0
  call nlaw(d, 1979)
  if (c(2) /= 10400 .or. c(59) /= 0) error stop "1979 EIC control"

  d(2) = 1
  d(8) = 0
  d(13) = 0
  d(12) = 0
  d(176:177) = 0
  d(11) = 60000
  d(85) = d(11)
  d(56) = 10000
  d(116) = 5000
  do year = 1983, 1986
    d(101) = year
    d(103) = year
    original = d
    extnd(49) = 0
    call nlaw(d, year)
    if (c(69) /= 55000) error stop "PUF AMT interest"
    if (c(31) /= 10000) error stop "PUF regular interest"
    extnd(49) = 56
    call nlaw(d, year)
    if (c(69) /= 60000 .or. c(31) /= 0) error stop "interest exclusion"
    if (any(d /= original)) error stop "interest restore"
  end do
end program
