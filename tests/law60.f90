! The CLI starts in 1960 and rounds output to cents. Test the
! earlier dividend boundaries and the credit before cent rounding.
program test_law60
  implicit none
  double precision :: d(255), c(255), wages, dividends
  logical :: isexe, agevars, depvars, ispuf
  common /newshr/ c
  common /comexe/ isexe, agevars, depvars, ispuf
  integer :: id, year, status
  character(128) :: line

  ! No age or dependent-count inputs: numlt uses depx alone.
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
end program
