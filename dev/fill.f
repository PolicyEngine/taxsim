      program p
      implicit double precision(a-h,o-z)
      logical lf,b
      character(len=4) ch
      integer kf
      call dirty
      b=lf(1)
      call dirty
      write(*,*) 'real fn',rf(1),' int fn',kf(1),' log fn',b
      call dirty
      call ent1(1)
      call dirty
      call ent2(1)
      call dirty
      call eq
      call dirty
      call cha
      call dirty
      call dat(1)
      call dirty
      call big
      end
      subroutine dirty
      double precision a(400)
      volatile a
      a=123.5d0
      end
      double precision function rf(i)
      if(i.eq.2) rf=1d0
      end
      integer function kf(i)
      if(i.eq.2) kf=1
      end
      logical function lf(i)
      if(i.eq.2) lf=.true.
      end
      subroutine ent1(i)
      double precision s
      if(i.eq.2) s=1d0
      goto 2
      entry ent2(i)
      if(i.eq.3) s=2d0
2     continue
      write(*,*) 'entry local',s
      end
      subroutine eq
      double precision a,b(3)
      equivalence(a,b)
      write(*,*) 'equivalence',a,b(3)
      end
      subroutine cha
      character(len=4) c
      write(*,*) 'char',ichar(c(1:1)),ichar(c(4:4))
      end
      subroutine dat(i)
      double precision x(3),y
      complex*16 z
      data x(1)/1d0/
      write(*,*) 'part DATA',x(2),y,z
      end
      subroutine big
      double precision x(9000)
      write(*,*) 'big array',x(5)
      end
