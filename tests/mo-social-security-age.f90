! Direct callers can supply an aged count without individual ages.
! The CSV reader derives the count from the ages, so test motax22 here.
! From the repository root, after tools/build.sh
! sed '/^        program taxsim$/,/^      end *$/d' build/taxsim.f > build/lib.f
! gfortran -w -fdefault-real-8 -fdefault-double-8 -fcheck=bounds build/lib.f tests/mo-social-security-age.f90 -o build/test-mo
! build/test-mo 2022
! build/test-mo 2023
program test_mo_social_security_age
  implicit none
  integer :: year
  character(4) :: arg
  double precision :: d(255), c(255), tax, calc(25), params(13), extnd(0:100)
  common /calc/ calc
  common /psubr/ params, extnd

  call get_command_argument(1, arg)
  read(arg, *) year
  params = 0
  extnd = 0
  extnd(88) = 1
  c = 0
  d = 0
  d(2) = 1
  d(7) = 1
  d(85) = 30000
  d(91) = 20000
  c(2) = 39600
  c(79) = 9600
  select case (year)
  case (2022)
    c(3) = 14700
    c(52) = 2782.50d0
  case (2023)
    c(3) = 15700
    c(52) = 2648
  case default
    error stop 'expected 2022 or 2023'
  end select

  ! MO-A Part 3 Section C, 2022 and 2023. An aged filer meets the
  ! age-62 test. Reduce the deduction by excess AGI once.
  call check(1, 0, 9600)
  call check(0, 0, 0)
  call check(0, 61, 0)
  call check(0, 62, 9600)
  c(2) = 86000
  c(52) = 0
  call check(1, 0, 8600)
  d(2) = 2
  d(7) = 2
  c(2) = 101000
  call check(1, 0, 8600)
contains
  subroutine check(aged, age, expected)
    integer, intent(in) :: aged, age, expected
    double precision :: deduction
    calc = 0
    d(9) = aged
    d(205) = age
    call motax22(d, c, tax, year)
    ! calc(7) is Missouri taxable income. At $39,600 the federal
    ! deduction is 25% of tax. The phaseout probes set that tax to 0.
    deduction = c(2) - c(3) - 0.25d0*c(52) - calc(7)
    if (abs(deduction - expected) > 1d-6) then
      print *, year, aged, age, 'expected', expected, 'got', deduction
      error stop 'MO-A Social Security deduction'
    end if
  end subroutine
end program
