      subroutine stop
      logical isexe,agevars,depvars,ispuf
      common/comexe/isexe,agevars,depvars,ispuf
      if(isexe) then
        stop
      else
        return
      endif
      end
