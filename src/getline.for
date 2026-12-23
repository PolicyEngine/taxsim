      block data bnmls
      common/parms/exist,nmls
      character(len=1024) nmls
      logical exist
      data nmls/" "/
      end

      subroutine getline(line,iend)
c cut is true when a line holds more than line's 1,024 characters.
c Commas and blanks past that point carry nothing and don't count.
c Read on in pieces to the end of the line, however long it is.
      character(len=1024) line,nmls,piece
      integer ios
      common/parms/filenml,nmls
      common/linecut/cut
      logical iend,filenml,cut,first
      
      iend=.false.

1     continue
         cut=.false.
         first=.true.
3        continue
            piece=' '
            read(*,100,advance='no',iostat=ios) piece
            if(first) then
               if(ios.ne.0.and..not.is_iostat_eor(ios)) goto 99
               line=piece
            else
               if(verify(piece,' ,"'//char(9)//char(13)).gt.0)
     &            cut=.true.
            endif
            first=.false.
         if(ios.eq.0) goto 3
100      format(a1024)
         if(line(1:1).eq.'#'  ) goto  1
         if(line     .eq." "  ) goto  1
         if(index(line,":").gt.0) goto 1    
         if(index(line,"essage").gt.0) goto 1
         if(line(1:2).eq.'--' ) goto 1
         if(line(1:6).eq.'submit') goto 99
         if(index(line,"params").gt.0) then 
             nmls=line
2            continue
             if(index(line,"/").eq.0.and.
     &          index(line,"end").eq.0) then
               read(*,100,end=99) line
               nmls=trim(nmls)//" "//trim(line)
               goto 2
             endif
             goto 1
         endif
         return
99    continue
      iend=.true.
      return
      end                     

      subroutine testgetline
c      program test
      logical iend,filenml
      character(len=1024) a,b
      common/parms/filenml,b
1     continue
         call getline(a,iend)
         if(iend) goto 99
         write(*,*) 'a=',trim(a)
         write(*,*) 'b=',trim(b)
      goto 1
99    continue
      write(*,*) 'finalb=',trim(b)
      stop
      end
