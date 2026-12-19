! The CLI starts in 1960 and rounds output to cents. Test the
! earlier dividend boundaries and the credit before cent rounding.
program test_law60
  implicit none
  double precision :: d(255), c(255), wages, dividends
  logical :: isexe, agevars, depvars, ispuf
  common /newshr/ c
  common /comexe/ isexe, agevars, depvars, ispuf
  double precision :: top(86), rate(86), base(87)
  integer :: first(3)
  common /tab74/ top, rate, base, first
  integer :: id, year, status
  character(128) :: line

  ! No age or dependent-count inputs: numlt uses depx alone.
  isexe = .false.
  ispuf = .false.
  agevars = .false.
  depvars = .false.
  read (*, '(a)') line
  print '(a)', 'taxsimid,fiitax,credit'
  do
    read (*, '(a)', end=100) line
    if (line(1:1) == '#') cycle
    read (line, *) id, year, status, wages, dividends
    d = 0d0
    c = 0d0
    d(2) = status
    d(7) = status  ! One exemption if single, two if joint.
    d(11) = wages
    d(12) = dividends + .001d0  ! As in taxsim.for.
    d(176) = d(12)
    call law60(d, year)
    print '(i0,",",f0.2,",",f0.5)', id, c(1), c(58)
  end do
100 continue

  ! This driver links bl62 only. Supply the two 1976 schedule
  ! intervals used below (1040 instructions, page 31).
  first(1:2) = [1, 3]
  top(1:4) = [8000, 10000, 12000, 16000]
  rate(2) = .25d0
  base(2) = 1590
  rate(4) = .25d0
  base(4) = 2260

  ! Schedule RP (1976), line 2b(ii). The reported credit equals
  ! the falling cap, so the next wage dollar costs 25 - 2 + 7.5%.
  ispuf = .true.
  d = 0d0
  c = 0d0
  d(2:3) = 1
  d(7) = 1
  d(205) = 62
  d(11) = 1500
  d(85) = 1500
  d(20) = 9000
  d(32) = 352.50d0
  d(96) = -1
  d(103) = 1976
  call law60(d, 1976)
  if (abs(c(1) - 1089d0) > 1d-6) error stop "Schedule RP tax"
  if (abs(c(54) - 352.50d0) > 1d-6) error stop "Schedule RP credit"
  if (abs(c(72) - 30.50d0) > 1d-5) error stop "Schedule RP rate"

  ! A separate filer can only elect the former retirement
  ! income credit. Its individual base cannot exceed $1,524.
  d(2) = 6
  d(9) = 1
  d(11) = 0
  d(85) = 0
  d(205) = 72
  c = 0d0
  call law60(d, 1976)
  if (abs(c(54) - 228.60d0) > 1d-6) error stop "Former section 37"
end program
