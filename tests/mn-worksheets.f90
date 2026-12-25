! Direct inputs unavailable in CSV include education expenses and
! blindness. Exercise both Minnesota calculators through mntax.
program test_mn_worksheets
  implicit none
  integer :: year, status
  double precision :: d(255), c(255), calc(25), params(13)
  double precision :: extnd(0:100), before, after, credit, income, rate
  common /calc/ calc
  common /psubr/ params, extnd

  params = 0
  extnd = 0
  d = 0
  c = 0
  d(8) = 1
  d(208) = 1
  d(205) = 40
  d(243) = 10
  c(2) = 30000
  do year = 1999, 2025
    d(101) = year
    do status = 1, 6
      d(2) = status
      d(7) = merge(2, 1, status == 2)
      calc = 0
      calc(1) = 30000
      d(143:144) = 0
      call mntax(d, c, before, year)
      calc = 0
      calc(1) = 30000
      d(143:144) = 400
      call mntax(d, c, after, year)
      credit = merge(800, 600, year < 2002)
      if (status == 3 .or. status == 6) credit = 0
      if (abs(before - after - credit) > 1d-7) then
        print *, year, status, credit, before - after
        error stop 'Minnesota education credit'
      end if
    end do
  end do

  ! 2012 M1M line 2, one blindness box. The state tax addition
  ! already uses up the excess over $4,950 + $1,150.
  d = 0
  c = 0
  calc = 0
  d(2) = 6
  d(7) = 1
  d(10) = 1
  d(50) = 8000
  d(101) = 2012
  ! Federal AGI includes TAXSIM's .001 dividend.
  c(2) = 120000.001d0
  c(24) = 10000
  c(26) = 1
  c(83) = 3800
  call mntax(d, c, after, 2012)
  if (abs(calc(7) - 110100) > 1d-7) error stop 'M1M line 2'

  ! Isolate the 1985 rate without a federal income tax deduction.
  ! $3 plus 1.3% of $150. On $9,000 the personal credit leaves
  ! $389.20 before comparing the two federal tax elections.
  income = 450
  call mnrate(6, income, 0d0, 1985, before, rate, d)
  if (abs(before - 4.95d0) > 1d-7) error stop '1985 second band'
  income = 9000
  call mnrate(6, income, 0d0, 1985, before, rate, d)
  if (abs(before - 70 - 389.20d0) > 1d-7) error stop '1985 tax'
end program
