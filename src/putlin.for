      subroutine putlin(a,n)
c remove spaces from a and write to standard out.
      character(len=1024) a
      character(len=8) format
      format=" "
      j=0
      do 10 i=1,n
        if(a(i:i).ne." ") then
          if(a(i:i).eq."/") goto 20
          j=j+1
          a(j:j)=a(i:i)
        endif
10      continue
20    continue
      format(1:2)="(a"
      format(7:7)=")"
      write(format(3:6),'(i4)') j
      write(*,format) a(1:j)
      return
      end
