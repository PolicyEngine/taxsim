      integer function itablt(x,n,y)
      implicit double precision(a-h,o-z)
      dimension x(n)
      do i=1,n
         if(i.lt.n) then 
            if(x(i).gt.x(i+1)) then 
               write(*,*) 'TAXSIM: non-montonicity in itablt()'
               write(*,*)'TAXSIM: ',i,y
               write(*,*)'TAXSIM: ',sngl(x(i)),sngl(x(i+1))
               call abort
            endif
         endif
         itablt=i
         if(y.lt.x(i)) exit
      enddo
      return
      end
