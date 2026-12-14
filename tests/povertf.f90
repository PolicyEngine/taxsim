! Neither 2016 nor 2026 reaches povertf through an active CSV calculation.
! gfortran -fcheck=bounds tests/povertf.f90 src/povertf.for -o build/test-povertf
program test_povertf
  implicit none
  double precision, external :: povertf
  integer :: people
  ! 81 FR 4036, including the first household above eight persons.
  integer, parameter :: hhs2016(9) = [11880, 16020, 20160, 24300, 28440, &
                                      32580, 36730, 40890, 45050]

  do people = 1, size(hhs2016)
    if (povertf(2016, people - 1) /= hhs2016(people)) error stop '2016 guideline'
  end do
  ! First and last years with uniform increments (2017-02076, 2026-00755).
  if (povertf(2017, 1) /= 16240) error stop '2017 two persons'
  if (povertf(2026, 0) /= 15960) error stop '2026 one person'
  if (povertf(2026, 1) /= 21640) error stop '2026 two persons'
end program

! The published amounts should never require an inflation projection.
double precision function xndxa(law)
  integer law
  error stop 'unexpected projection'
end function
