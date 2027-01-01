! Kansas stops using wage FICA after 1987 and Vermont first calls
! socsec in 1995. No CSV state-year selection reaches the gap.
program test_socsec
  implicit none
  double precision, external :: socsec
  double precision :: d(255), c(255)
  integer :: year
  ! Employee tax on $150,000. SSA contribution and benefit bases
  ! https://www.ssa.gov/oact/cola/cbb.html and TAXSIM employee rates.
  double precision, parameter :: high(1977:1994) = [ &
       965.25d0, 1070.85d0, 1403.77d0, 1587.67d0, 1975.05d0, &
      2170.80d0, 2391.90d0, 2532.60d0, 2791.80d0, 3003.00d0, &
      3131.70d0, 3379.50d0, 3604.80d0, 3924.45d0, 5123.30d0, &
      5328.90d0, 5528.70d0, 5932.20d0 ]

  d = 0
  c = 0
  do year = 1977, 1994
    d(2) = 1
    d(11) = 150000
    call check(year, high(year))
    d(2) = 2
    d(85:86) = 150000
    d(11) = sum(d(85:86))
    call check(year, 2 * high(year))
  end do

  ! One wage between the two bases and one above both.
  d(85) = 100000
  d(11) = sum(d(85:86))
  call check(1991, high(1991) + .062d0 * 53400 + .0145d0 * d(85))
  call check(1992, high(1992) + .062d0 * 55500 + .0145d0 * d(85))
  call check(1993, high(1993) + .062d0 * 57600 + .0145d0 * d(85))
  call check(1994, high(1994) + .062d0 * 60600 + .0145d0 * d(85))

  ! The state wage computation leaves the other payroll amounts alone.
  d(85) = -5000
  d(11) = sum(d(85:86))
  c(175) = 123
  d(44) = 45
  c(180) = 67
  call check(1993, high(1993) + 123 + 45)
  call check(2020, 10712.40d0 + 123 + 45 + 67)
  d(85) = 0
  d(11) = d(86)
  call check(2020, 10712.40d0 + 123 + 45 + 67)
contains
  subroutine check(law, expected)
    integer, intent(in) :: law
    double precision, intent(in) :: expected
    double precision :: actual
    actual = socsec(d, c, law)
    if (abs(actual - expected) < 1d-8) return
    print *, law, 'expected', expected, 'got', actual
    error stop 'socsec'
  end subroutine
end program

! hhprofits in src/00util.for calls stflate, which is in src/misc.for.
! This test never reaches it, but the linker needs a function.
double precision function stflate(d)
  implicit none
  double precision :: d(255)
  stflate = d(1) * 0 + 1
end function stflate
