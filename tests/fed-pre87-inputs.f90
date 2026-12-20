! The CSV driver supplies only d(56) and mirrors d(12) into d(176).
! Exercise the PUF field and split dividends directly through nlaw.
program test_pre87_inputs
  implicit none
  double precision :: d(255), c(255), params(13), extnd(0:100)
  double precision :: original(255), control(255)
  logical :: isexe, agevars, depvars, ispuf
  integer :: year, status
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

  ! Both internal separate statuses use the spouse's election.
  ! CSV mstat 3 instead maps to single or head of household.
  d = 0
  d(3) = 2
  d(4) = -1
  d(7) = 1
  d(11) = 20000
  d(85) = d(11)
  d(96) = -1
  d(50:52) = [300, 150, 50]
  extnd(49) = 0
  do year = 1977, 1986
    d(101) = year
    d(103) = year
    do status = 3, 6, 3
      d(2) = status
      extnd(51) = 2
      call nlaw(d, year)
      if (c(26) /= 1 .or. c(24) /= 500 .or. c(215) /= 300) &
        error stop "mandatory separate itemization"
      if (c(29) /= d(11) - c(83) - 500) error stop "unused ZBA"
      extnd(51) = 0
      call nlaw(d, year)
      if (c(26) /= 0 .or. c(215) /= 0) error stop "optional MFS"
    end do
  end do

  ! The PUF can provide the senior count without individual ages.
  ! Schedule R uses the $7,500 AGI threshold for a surviving spouse.
  d = 0
  d(3) = 1
  d(7) = 1
  d(9) = 1
  d(11) = 10500
  d(85) = d(11)
  d(96) = -1
  do year = 1977, 1986
    d(101) = year
    d(103) = year
    do status = 1, 5, 4
      d(2) = status
      d(8) = merge(1, 0, status == 5)
      d(32) = 750
      call nlaw(d, year)
      if (c(54) /= merge(150, 525, year < 1984)) &
        error stop "Schedule R senior count and AGI threshold"
      d(32) = 100
      call nlaw(d, year)
      if (c(54) /= 100) error stop "PUF Schedule R claim cap"
    end do
  end do

  ! The CSV driver ends at 2025 and has no base field for d(92).
  ! Test the same option 86 and senior rules through nlaw in 2026.
  d = 0
  d(9) = 1
  d(11) = 30000
  d(85) = d(11)
  d(91) = 24000
  d(92) = 1234
  d(96) = -1
  d(101) = 2026
  d(103) = 2026
  d(205) = 67
  extnd(49) = 0
  extnd(86) = 1
  do status = 1, 6
    if (status == 5) cycle
    d(2) = status
    d(3) = merge(2, 1, status == 3 .or. status == 6)
    d(7) = merge(2, 1, status == 2)
    d(8) = merge(1, 0, status == 4 .or. status == 6)
    call nlaw(d, 2026)
    if (d(3) == 2) then
      if (c(221) /= 0) error stop "MFS senior deduction"
      if (c(79) /= 1234 .or. c(2) /= 31234 .or. c(227) /= 1) &
        error stop "MFS supplied benefits"
    else
      if (c(221) /= 6000) error stop "missing senior deduction"
      if (c(79) /= merge(5000, 11300, status == 2)) &
        error stop "option 86 replaced computed benefits"
    end if
  end do
end program
